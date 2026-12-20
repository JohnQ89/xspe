#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Run vkcost into results/<date>, sampling the clocks every 250 ms into clocks.csv: nvidia-smi where it
# exists, else an AMD card's amdgpu files (Linux).
# usage: run.sh VKCOST_BINARY [OUT_DIR] [vkcost options...]   (--missing-from RESULTS among them: README.md)
set -eu
bin=$1; shift
out=${1:-results/$(date +%Y-%m-%d)}; [ $# -gt 0 ] && shift
mkdir -p "$out"

# the device selected by --device (PCI address DDDD:BB:DD.F, index, or name substring): inspect it before
# choosing nvidia-smi vs amdgpu sysfs so hybrid AMD+NVIDIA and multi-NVIDIA hosts sample the measured GPU
dev=
pci=
prev=
for a in "$@"; do
    if [ "$prev" = --device ]; then
        dev=$a
        case $a in ????:??:??.?) pci=$a ;; esac
    else
        case $a in
            --device=*)
                dev=${a#--device=}
                case $dev in ????:??:??.?) pci=$dev ;; esac
                ;;
        esac
    fi
    prev=$a
done

pci_vendor() {
    p=$1
    if [ -r "/sys/bus/pci/devices/$p/vendor" ]; then
        cat "/sys/bus/pci/devices/$p/vendor"
        return 0
    fi
    for d in /sys/class/drm/card[0-9]*/device; do
        if [ "$(basename "$(readlink -f "$d")")" = "$p" ] && [ -r "$d/vendor" ]; then
            cat "$d/vendor"
            return 0
        fi
    done
    return 0
}

amd_card() {
    for d in /sys/class/drm/card[0-9]*/device; do
        if [ -n "$pci" ] && [ "$(basename "$(readlink -f "$d")")" != "$pci" ]; then
            continue
        fi
        if [ -r "$d/vendor" ] && [ "$(cat "$d/vendor")" = 0x1002 ] && [ -r "$d/pp_dpm_sclk" ]; then
            echo "$d"
            return 0
        fi
    done
    return 0
}

# one amdgpu sample: the shader and memory clocks in use (the * line), load, edge temperature, power
amd_sample() {
    d=$1
    h=$(ls -d "$d"/hwmon/hwmon* 2>/dev/null | head -1) || true
    s=$(sed -n 's/.*: \([0-9]*\)Mhz \*$/\1/p' "$d/pp_dpm_sclk" 2>/dev/null) || true
    m=$(sed -n 's/.*: \([0-9]*\)Mhz \*$/\1/p' "$d/pp_dpm_mclk" 2>/dev/null) || true
    b=$(cat "$d/gpu_busy_percent" 2>/dev/null) || true
    t=
    p=
    if [ -n "$h" ] && [ -r "$h/temp1_input" ]; then
        t=$(( $(cat "$h/temp1_input") / 1000 ))
    fi
    for f in power1_average power1_input; do
        if [ -n "$h" ] && [ -r "$h/$f" ]; then
            p=$(awk '{printf "%.1f", $1 / 1e6}' "$h/$f")
            break
        fi
    done
    echo "$(date '+%Y-%m-%d %H:%M:%S.%3N'),$s,$m,$b,$t,$p"
}

start_nvidia() {
    if [ -n "$pci" ]; then
        nvidia-smi -i "$pci" \
            --query-gpu=timestamp,clocks.gr,clocks.sm,clocks.mem,pstate,temperature.gpu,power.draw,utilization.gpu \
            --format=csv -lms 250 > "$out/clocks.csv" &
    else
        nvidia-smi --query-gpu=timestamp,clocks.gr,clocks.sm,clocks.mem,pstate,temperature.gpu,power.draw,utilization.gpu \
            --format=csv -lms 250 > "$out/clocks.csv" &
    fi
    smp=$!
}

smp=
card=
if [ -n "$pci" ]; then
    vendor=$(pci_vendor "$pci")
    case $vendor in
        0x1002) card=$(amd_card) ;;
        0x10de) command -v nvidia-smi >/dev/null 2>&1 && start_nvidia ;;
    esac
elif [ -n "$dev" ]; then
    dev_lc=$(printf '%s' "$dev" | tr '[:upper:]' '[:lower:]')
    case $dev_lc in
        *amd*|*radeon*|*radv*|*navi*|*vega*|*rdna*)
            card=$(amd_card)
            ;;
        *intel*|*arc*|*uhd*|*iris*|*llvmpipe*|*lavapipe*|*swiftshader*)
            ;;
        *)
            if command -v nvidia-smi >/dev/null 2>&1; then
                start_nvidia
            else
                card=$(amd_card)
            fi
            ;;
    esac
elif command -v nvidia-smi >/dev/null 2>&1; then
    start_nvidia
else
    card=$(amd_card)
fi
if [ -n "$card" ]; then
    echo "timestamp,sclk_mhz,mclk_mhz,busy_pct,edge_c,power_w" > "$out/clocks.csv"
    (while :; do amd_sample "$card" >> "$out/clocks.csv"; sleep 0.25; done) &
    smp=$!
fi
start=$(date +%s)
rc=0
"$bin" --out "$out" "$@" 2> "$out/progress.txt" || rc=$?
echo "exit $rc, $(( $(date +%s) - start )) s" > "$out/run.txt"
[ -n "$smp" ] && kill "$smp"
exit $rc
