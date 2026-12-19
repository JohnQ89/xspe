;;;; beregs.lisp - the Cell's MMIO registers outside the SPEs and the IIC, as [CBEREG] gives them.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; One entry for each register of [CBEREG]'s memory maps (2, 4, 5, 7 to
;;;; 11): (offset name width reset access mask), the offset from
;;;; BE_MMIO_Base, the width in bytes, the value at POR, the access (:rw,
;;;; :ro, :wo) and the bits a write keeps (the register's fields; bits that
;;;; [CBEREG] marks "not implemented" or Reserved read 0). Each comment
;;;; gives the section and the fields in [CBEREG]'s MSB-0 numbering.
;;;; be.lisp turns the table into the registers' storage and lookup.
;;;;
;;;; Where [CBEREG] gives no value at POR (set by scan, or "N/A"), the value
;;;; is 0 and the comment says *(a gap)*. Where the PS3's own value is known
;;;; (the configuration ring sets it for the PS3's chip), a "PS3:" comment
;;;; names it; be.lisp's header gives the reasons.
;;;;
;;;; A line ";; BEHAVIOUR:" copies what [CBEREG] says a register does
;;;; beyond keeping a value. Those effects are not described yet: such a
;;;; register keeps the value written. Each one is described when a run
;;;; needs it (and its BEHAVIOUR line then moves to the code).
;;;;
;;;; The tables were transcribed from [CBEREG] by a model and checked by
;;;; the lead at the registers LV0 and LV1 use, and at samples.

(in-package :sys.ps3.hw)

(def-be-regs
;; ---- the PPE privilege area: L2, CIU, NCU, BIU ([CBEREG] 2)
  ;; Offsets are the full offsets from BE_MMIO_Base, not offsets from each unit. The PPE Privilege area starts at
  ;; BE_MMIO_Base + x'500000' ([CBEREG] Table 1-3). Table 2-1 and each section give x'500 nnn' in full.
  ;; Gap: Table 2-1 lists L2_ModeSetup1 at x'858', but x'858' is also listed as Reserved. Section 2.1.3 gives
  ;; x'500848'. The entry below uses x'500848'.
  ;; Gap: the BIU registers are in Table 2-1 (section 2.4), but the BIU FIR bit fields are out of scope of this
  ;; manual (Appendix A.11, p. 343). Their reset values, access types and field layouts are not given there.
  ;; L2 (Level 2 cache) at BE_MMIO_Base + x'500000' ([CBEREG] Table 2-1)
  (#x500300 l2-rmt-index 8 #x0000000000000000 :rw #x0000000000000000) ; [CBEREG] Table 2-1 L2_RMT_Index: not implemented, mask 0
  ;; BEHAVIOUR: a field value of '00000000' in an RMT row is treated as '11111111'. Disabling all sets in a row is not allowed ([CBEREG] 2.1.1, programming note).
  (#x500310 l2-rmt-data 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 2.1.1 L2_RMT_Data: RMT_r0 0:7, RMT_r1 8:15, RMT_r2 16:23, RMT_r3 24:31, RMT_r4 32:39, RMT_r5 40:47, RMT_r6 48:55, RMT_r7 56:63
  (#x500800 l2-fir 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 2.1.2 L2_FIR: FIR read (read only); 0:42 Reserved, 43 CE, 44 UE, 45 special_UE, 46 Data_NCU_Derr, 47 dir_par_error, 48 dir_ckstp, 49 hang_detect, 50 Int_NCU_Derr, 51 storQ_par_error, 52 hang_pulse_error, 53 unex_data, 54 unex_cresp, 55 unex_MERSI, 56 storQ_error, 57 PAAM_error, 58 quad0_CE, 59 quad1_CE, 60 quad2_CE, 61 quad3_CE, 62 multi_cache_CE, 63 multi_dir_par_error
  (#x500810 l2-fir-set 8 #x0000000000000000 :wo #x00000000001FFFFF) ; [CBEREG] 2.1.2 L2_FIR_Set: FIR set (write only); fields as L2_FIR, 43:63
  ;; BEHAVIOUR: [CBEREG] 3.2.4 note: a '1' written to MFC_FIR_Reset clears the MFC_FIR bit, and FIR registers in other units write a '0' to FIR_Reset to clear the FIR bit. Section 2.1.2 gives no set/reset rule for L2, so the two statements are not checked here.
  (#x500820 l2-fir-reset 8 #x00000000001FFFFF :wo #x00000000001FFFFF) ; [CBEREG] 2.1.2 L2_FIR_Reset: FIR reset (write only); fields as L2_FIR, 43:63; POR value x'00000000_001FFFFF' (2.1.2 note)
  (#x500808 l2-fir-err 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 2.1.2 L2_FIR_Err: error mask read (read only); fields as L2_FIR, 43:63
  (#x500818 l2-fir-err-set 8 #x0000000000000000 :wo #x00000000001FFFFF) ; [CBEREG] 2.1.2 L2_FIR_Err_Set: error mask set (write only); fields as L2_FIR, 43:63
  (#x500828 l2-fir-err-reset 8 #x00000000001FFFFF :wo #x00000000001FFFFF) ; [CBEREG] 2.1.2 L2_FIR_Err_Reset: error mask reset (write only); fields as L2_FIR, 43:63; POR value x'00000000_001FFFFF' (2.1.2 note)
  (#x500830 l2-fir-chkstpenbl 8 #x0000000000000000 :rw #x00000000001FFFFF) ; [CBEREG] 2.1.2 L2_FIR_ChkStpEnbl: checkstop enable; fields as L2_FIR, 43:63
  ;; BEHAVIOUR: L2_Stop_TO_Dis (bit 59): 0 stops the L2 on an NCU data timeout (FIR bit 52, checkstop); 1 sends the L2 through recovery, sets L2_FIR[46] and sends a machine check ([CBEREG] 2.1.3). L2_Stop_Ins_Derr_Dis (bit 60): 0 stops and holds the state on a Data_err on an NCU instruction fetch; 1 continues ([CBEREG] 2.1.3). L2_Stop_Data_Derr_En (bit 61): 1 sets L2_FIR[46], sends a machine check and stops the L2; 0 continues and sends a machine check ([CBEREG] 2.1.3).
  (#x500848 l2-mode-setup-1 8 #x0000000000000000 :rw #x000000000000001F) ; [CBEREG] 2.1.3 L2_ModeSetup1: 0:58 Reserved, 59 L2_Stop_TO_Dis, 60 L2_Stop_Ins_Derr_Dis, 61 L2_Stop_Data_Derr_En, 62:63 RMT_Mode (00 pseudo-RMT, 01 not allowed, 10 binary LRU, 11 direct-mapped)
  ;; BEHAVIOUR: with mach_chk_en (bit 63) at 0, a recoverable error is reported when L2_FIR[46] is set. A machine check interrupt (vector x'200') occurs whatever the setting when L2_FIR[46] is set ([CBEREG] 2.1.4).
  (#x500870 l2-machchk-en 8 #x0000000000000000 :rw #x0000000000000001) ; [CBEREG] 2.1.4 L2_Machchk_en: 0:62 Reserved, 63 mach_chk_en
  ;; CIU (Core Interface Unit) at BE_MMIO_Base + x'500000' ([CBEREG] Table 2-1)
  (#x500900 ciu-fir 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 2.2.1 CIU_FIR: FIR read (read only); 0 IP, 1 DP, 2 PN, 3 PD, 4 MS, 5 MT, 6 MH, 7 NL, 8 NS, 9 NT, 10 NI, 11 CP, 12:63 Reserved
  (#x500910 ciu-fir-set 8 #x0000000000000000 :wo #xFFF0000000000000) ; [CBEREG] 2.2.1 CIU_FIR_Set: FIR set (write only); fields as CIU_FIR, 0:11
  ;; BEHAVIOUR: [CBEREG] 3.2.4 note: a '1' written to MFC_FIR_Reset clears the MFC_FIR bit, and FIR registers in other units write a '0' to FIR_Reset to clear the FIR bit. Section 2.2.1 gives no set/reset rule for CIU, so the two statements are not checked here.
  (#x500920 ciu-fir-reset 8 #xFFF0000000000000 :wo #xFFF0000000000000) ; [CBEREG] 2.2.1 CIU_FIR_Reset: FIR reset (write only); fields as CIU_FIR, 0:11; POR value x'FFF00000_00000000' (2.2.1 note)
  (#x500908 ciu-fir-err 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 2.2.1 CIU_FIR_Err: error mask read (read only); fields as CIU_FIR, 0:11
  (#x500918 ciu-fir-err-set 8 #x0000000000000000 :wo #xFFF0000000000000) ; [CBEREG] 2.2.1 CIU_FIR_Err_Set: error mask set (write only); fields as CIU_FIR, 0:11
  (#x500928 ciu-fir-err-reset 8 #xFFF0000000000000 :wo #xFFF0000000000000) ; [CBEREG] 2.2.1 CIU_FIR_Err_Reset: error mask reset (write only); fields as CIU_FIR, 0:11; POR value x'FFF00000_00000000' (2.2.1 note)
  (#x500930 ciu-fir-chkstpenbl 8 #x0000000000000000 :rw #xFFF0000000000000) ; [CBEREG] 2.2.1 CIU_FIR_ChkStpEnbl: checkstop enable; fields as CIU_FIR, 0:11
  ;; BEHAVIOUR: IP (bit 0) and DP (bit 1) enable a recoverable cache parity error to increment the local recoverable-error counter ([CBEREG] 2.2.2).
  (#x500938 ciu-ere 8 #x0000000000000000 :rw #xC000000000000000) ; [CBEREG] 2.2.2 CIU_ERE: 0 IP, 1 DP, 2:63 Reserved
  ;; BEHAVIOUR: RC (bits 0:5) counts PPU recoverable errors (L1 instruction and data cache parity) up to all ones, then asserts the local carry to the TCU. It freezes at 63 and at a checkstop, and is reset by the TCU or preset by MMIO ([CBEREG] 2.2.3).
  (#x500940 ciu-rec 8 #x0000000000000000 :rw #xFC00000000000000) ; [CBEREG] 2.2.3 CIU_REC: 0:5 RC (local recoverable-error counter for the PPU), 6:63 Reserved
  ;; BEHAVIOUR: PE (bit 4) enables data prefetch. To disable it, deactivate all data prefetch streams before clearing this bit ([CBEREG] 2.2.4). PP (bit 5) limits data prefetch to 4 KB and stops at the 4 KB boundary ([CBEREG] 2.2.4). PL (bit 10) disables the outstanding request limit and forces the count to four ([CBEREG] 2.2.4).
  (#x500948 ciu-mode-setup 8 #x0100000000000000 :rw #xFFF8000000000000) ; [CBEREG] 2.2.4 CIU_ModeSetup: 0 IP, 1 AC, 2:3 Rsvd_I (latch bits, value read is value written), 4 PE, 5 PP, 6 PS, 7:9 PR, 10 PL, 11 PH, 12 PA, 13:63 Reserved
  ;; NCU (Noncacheable Unit) at BE_MMIO_Base + x'500000' ([CBEREG] Table 2-1)
  ;; BEHAVIOUR: LB (bit 6) set makes the NCU issue SYNC or EIEIO to the EIB for lwsync. Clear, it issues no bus operation for lwsync. LM (bit 7) selects EIEIO (1) or SYNC (0) for lwsync when LB is set ([CBEREG] 2.3.1).
  (#x500A48 ncu-mode-setup 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] 2.3.1 NCU_ModeSetup: 0 GD (store gathering disable), 1:4 TC (store-gather timeout count, high bits), 5 TD (store-gather timeout disable), 6 LB (lwsync bus operation), 7 LM (lwsync mapping), 8:63 Reserved
  ;; BIU (Bus Interface Unit) at BE_MMIO_Base + x'500000' ([CBEREG] Table 2-1)
  ;; Gap: the BIU FIR fields, reset values and access types are out of scope of this manual (Appendix A.11, p. 343).
  ;;      Masks below are all bits, since no bit is marked Reserved. Access types follow the L2 and CIU pattern. BIU_FIR_Err is R/W per Table 2-1.
  (#x500B00 biu-fir 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] Table 2-1 BIU_FIR: FIR read (read only); field layout out of scope (A.11); *(a gap: [CBEREG] gives no value)* for reset
  (#x500B10 biu-fir-set 8 #x0000000000000000 :wo #xFFFFFFFFFFFFFFFF) ; [CBEREG] Table 2-1 BIU_FIR_Set: FIR set (write only); field layout out of scope (A.11); *(a gap: [CBEREG] gives no value)* for reset
  (#x500B20 biu-fir-reset 8 #x0000000000000000 :wo #xFFFFFFFFFFFFFFFF) ; [CBEREG] Table 2-1 BIU_FIR_Reset: FIR reset (write only); field layout out of scope (A.11); *(a gap: [CBEREG] gives no value)* for reset
  (#x500B08 biu-fir-err 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] Table 2-1 BIU_FIR_Err: error mask (R/W, section A.11 out of scope); *(a gap: [CBEREG] gives no value)* for reset
  (#x500B18 biu-fir-err-set 8 #x0000000000000000 :wo #xFFFFFFFFFFFFFFFF) ; [CBEREG] Table 2-1 BIU_FIR_Err_Set: error mask set (write only); field layout out of scope (A.11); *(a gap: [CBEREG] gives no value)* for reset
  (#x500B28 biu-fir-err-reset 8 #x0000000000000000 :wo #xFFFFFFFFFFFFFFFF) ; [CBEREG] Table 2-1 BIU_FIR_Err_Reset: error mask reset (write only); field layout out of scope (A.11); *(a gap: [CBEREG] gives no value)* for reset
  (#x500B30 biu-fir-chkstpenbl 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] Table 2-1 BIU_FIR_ChkStpEnbl: checkstop enable (R/W); field layout out of scope (A.11); *(a gap: [CBEREG] gives no value)* for reset
  ;; BEHAVIOUR: bit 0 ResAllocOvrd is read only. It is a copy of bzf_bzl_ra_override in the BIU Configuration Scan Register, so it is left out of the mask ([CBEREG] 2.4.1). Bit 4 (L2_BE_MMIO_Base_MFD) at 0 lets the BIU send a reflected bus command to the L2 for a BE_MMIO_Base address, and at 1 sends it for any address when M = 1 ([CBEREG] 2.4.1).
  (#x500B48 biu-mode-setup-1 8 #x0000000000000000 :rw #x7803FFF80003FFF8) ; [CBEREG] 2.4.1 BIU_ModeSetup1: 0 ResAllocOvrd (read only), 1 ResAllocEn, 2:3 ResAllocGrp, 4 L2_BE_MMIO_Base_MFD, 5:13 Reserved, 14:28 MemMskReg_EIBAddr, 29:45 Reserved, 46:60 MemRng_EIBAddr, 61:63 Reserved
  ;; BEHAVIOUR: bits 34:63 MMIORng are read only. They are a copy of bz_bb_range0[22:51] of the MMIO range0 scan configuration ring, so they are left out of the mask ([CBEREG] 2.4.2).
  (#x500B50 biu-mode-setup-2 8 #x0000000000000000 :rw #x000003FF00000000) ; [CBEREG] 2.4.2 BIU_ModeSetup2: 0:21 Reserved, 22:31 IOIF1Msk, 32:33 Reserved, 34:63 MMIORng (read only)
  (#x500B60 biu-reserved-1 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 2.4.3 BIU_Reserved_1: 0:63 Rsvd_I (latch bits, value read is value written)
  (#x500B68 biu-reserved-2 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 2.4.3 BIU_Reserved_2: 0:63 Rsvd_I (latch bits, value read is value written)
  (#x500B70 biu-reserved-3 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 2.4.3 BIU_Reserved_3: 0:63 Rsvd_I (latch bits, value read is value written)

;; ---- pervasive: RAS, performance monitor, power and thermal ([CBEREG] 11)
  ;; Offsets: [CBEREG] Table 11-1 (section 11.1) gives each offset from x'509000', the start of the pervasive
  ;; register space. The full offset from BE_MMIO_Base is x'509000' + the table offset. Each register's
  ;; "Hex Offset From BE_MMIO_Base" line agrees with this rule.
  ;; Access: the Access Type line of each register description (section 11.x). Where Table 11-1 gives a
  ;; different value, the comment says so.
  ;; Mask: MSB-0 bits, from the field table of each register. Reserved and not-implemented bits are left out.
  ;; Table 1-3 (section 1) gives the areas: x'509400'-x'5097FF' Pervasive: Performance Monitor; x'509800'-x'509BFF'
  ;; Pervasive: Thermal and Power Management; x'509C00'-x'509FFF' Pervasive: RAS. The brief's list named x'509800'
  ;; as Performance Monitor; the manual names it Thermal and Power Management.
  ;; GAP: x'509C90' (64-bit, written by LV0) has no register. Table 11-1 lists x'C88' - x'CB8' as Reserved.
  ;; No entry is made for it.
  ;; Pervasive: RAS (fault isolation) at BE_MMIO_Base + x'509C00' ([CBEREG] Table 11-1, page 1 of 3)
  ;; BEHAVIOUR: After this register is written, its bits cannot be cleared except by rebooting the chip. It
  ;; collects the uncorrectable (clock stop) errors of the local units ([CBEREG] 11.2.1).
  (#x509C00 checkstop-fir 4 #x00000000 :rw #x3FFFF) ; [CBEREG] 11.2.1 checkstop_fir: reserved 0:13 (13 is written as zero); c1 14 (PPE/PPU), c2 15 (L2), c3 16 (BIU), c4 17 (CIU), c5 18 (MIC), c6 19 (BIC, IOC), c7 to c14 20 to 27 (SPE 0 to 7), c15 28 (external checkstop C4 pin), c16 29 (checkstop on trigger), c17 30 (any local recoverable error counter), c18 31 (checkstop by Cell BE is quiesced). Table 11-1 gives the access as R; the Access Type line gives MMIO Read/Write, and the entry follows the Access Type line.
  ;; BEHAVIOUR: This global register is updated by the local partitions. It collects the correctable errors of the local units ([CBEREG] 11.2.2).
  (#x509C08 recoverable-fir 4 #x00000000 :rw #x7FFE) ; [CBEREG] 11.2.2 recoverable_fir: reserved 0:16 and 31 (31 is written as zero); r0 17 (PPE-PPU), r1 18 (L2), r2 19 (BIU), r3 20 (CIU), r4 21 (MIC), r5 22 (BIC, IOC), r6 to r13 23 to 30 (SPE0 to SPE7). Table 11-1 gives the access as R; the Access Type line gives MMIO Read/Write, and the entry follows the Access Type line.
  ;; GAP: [CBEREG] Table 11-1 lists the access as R/R (section A.11). Section A.11 gives no bit layout and no reset value; the entry uses :ro and a zero mask.
  ;; spec_att_mchk_fir is a status register for the PPU quiesce state and the machine check and system error conditions (A.11).
  (#x509C10 spec-att-mchk-fir 4 #x00000000 :ro #x00000000) ; [CBEREG] A.11 spec_att_mchk_fir: *(a gap: [CBEREG] gives no reset value and no bit layout; Table 11-1 gives R/R)*
  ;; GAP: section A.11 gives no bit layout and no reset value for this register. The mask keeps all 32 bits (no field is known).
  (#x509C18 fir-mode-reg 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] A.11 fir_mode_reg: *(a gap: [CBEREG] gives no bit layout and no reset value; this is a global RAS logic control register)*
  ;; GAP: section A.11 gives no bit layout and no reset value for this register. The mask keeps all 32 bits (no field is known).
  (#x509C20 fir-enable-mask 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] A.11 fir_enable_mask: *(a gap: [CBEREG] gives no bit layout and no reset value; it is the mask register for global_fir, checkstop_fir, recoverable_fir and spec_att_mchk_fir)*
  ;; BEHAVIOUR: The bits are read from the pervasive section of the configuration ring at POR. The register is read only ([CBEREG] 11.2.3).
  ;; PS3: seven SPEs, SPE7 off *(unverified)* (be.lisp)
  (#x509C38 spe-available 4 #x000000FE :ro #x00000000) ; [CBEREG] 11.2.3 spe_available: reserved 0:23; s0 24 (SPE0), s1 25 (SPE1), s2 26 (SPE2), s3 27 (SPE3), s4 28 (SPE4), s5 29 (SPE5), s6 30 (SPE6), s7 31 (SPE7); 0 = SPU disabled, 1 = SPU available. *(a gap: the reset is N/A in [CBEREG] 11.2.3 and is set by the configuration ring at POR)*
  ;; BEHAVIOUR: The value is set from the configuration ring at POR (s0_s47 in bits 16:63). The register is read only ([CBEREG] 11.2.4).
  (#x509C80 serial-number 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.2.4 serial_number: reserved 0:15; s0_s47 16:63 (48-bit customer ID). *(a gap: [CBEREG] 11.2.4 gives the reset only as x'0000SSSS_SSSSSSSS', not a value)*
  ;; Performance monitor registers shared with the TLA at BE_MMIO_Base + x'509008' ([CBEREG] Table 11-1)
  (#x509008 group-control 4 #x00000000 :wo #xF0000000) ; [CBEREG] 11.3.1 group_control: group_0 0:1 (counter input mux bits 0:31: word 0 to 3), group_1 2:3 (counter input mux bits 32:63: word 0 to 3), Rsvd_I 4:7 (used only by the TLA; reads back zero, left out of the mask), reserved 8:31.
  (#x5090A8 debug-bus-control 4 #x00000000 :wo #xFFFFFF00) ; [CBEREG] 11.3.2 debug_bus_control: word_0 0:1, word_1 2:3, word_2 4:5, word_3 6:7, trigger_0 8:9, trigger_1 10:11, trigger_2 12:13, trigger_3 14:15, event_0 16:17, event_1 18:19, event_2 20:21, event_3 22:23; reserved 24:31.
  (#x509108 trace-buffer-high 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.3.3 trace_buffer_high: trace_buffer_data_0_15 0:15 (PM0, or PM0[0:15] as a 32-bit counter), data_16_31 16:31 (PM4, or PM0[16:31]), data_32_47 32:47 (PM1, or PM1[0:15]), data_48_63 48:63 (PM5, or PM1[16:31]).
  ;; BEHAVIOUR: The read address is incremented on each read of this register, so it must be read with a 64-bit MMIO read ([CBEREG] 11.3.4).
  (#x509110 trace-buffer-low 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.3.4 trace_buffer_low: trace_buffer_data_64_79 0:15 (PM2, or PM2[0:15]), data_80_95 16:31 (PM6, or PM2[16:31]), data_96_111 32:47 (PM3, or PM3[0:15]), data_112_127 48:63 (PM7, or PM3[16:31]).
  ;; BEHAVIOUR: The performance monitor controls the trace arrays as a hardware FIFO, so writing the trace address is unnecessary. It must be written to zero before the performance monitor is enabled in performance data trace modes. A read from an empty FIFO returns invalid data and sets the trace buffer underflow condition (pm_status bit 10) ([CBEREG] 11.3.5).
  (#x509118 trace-address 8 #x0000000000000000 :rw #xFFFFF00000000000) ; [CBEREG] 11.3.5 trace_address: write_address 0:9, read_address 10:19, full 20 (read only), empty 21 (read only), data_count 22:31 (read only), reserved 32:63. The mask keeps 0:19.
  (#x509120 ext-tr-timer 8 #x0000000000000000 :wo #xFFFF000000000000) ; [CBEREG] 11.3.6 ext_tr_timer: external_trace_timer 0:15 (16-bit up-counter, counts NClk/2 cycles); reserved 16:63.
  ;; Performance monitor only registers at BE_MMIO_Base + x'509400' ([CBEREG] Table 11-1)
  ;; BEHAVIOUR: Reading this register clears the status bits and resets any pending performance monitor interrupt. Writing it sets the interrupt mask: a 1 enables the interrupt and a 0 disables it ([CBEREG] 11.4.1).
  (#x509400 pm-status 4 #x00000000 :rw #xFFE00000) ; [CBEREG] 11.4.1 pm_status: counter_overflow 0:7 (one bit per counter 0 to 7), interval_time_out 8, trace_buffer_full 9, trace_buffer_underflow 10; reserved 11:31.
  (#x509408 pm-control 4 #x00000000 :wo #xFFFFFF80) ; [CBEREG] 11.4.2 pm_control: ena_perf_mon 0, stop_at_max 1, trace_mode 2:3, count_qualifiers 4:5, thermal_trace_en 6, 16_bit_counter 7:10, freeze 11, PPU_count_mode 12:13, trace_buffer_overwrite 14, trace_8_bits 15, external_trace_enable 16, PPU_thread0_address_trace_enable 17, PPU_thread1_address_trace_enable 18, PPU_thread0_bookmark_trace_enable 19, PPU_thread1_bookmark_trace_enable 20, SPU_address_trace_enable_0 21, SPU_address_trace_enable_1 22, SPU_bookmark_trace_enable_0 23, SPU_bookmark_trace_enable1 24; reserved 25:31.
  ;; BEHAVIOUR: A write goes to the initial value latch. A read returns the current count ([CBEREG] 11.4.3).
  (#x509410 pm-interval 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] 11.4.3 pm_interval: performance_monitor_interval 0:31 (32-bit up-counter, core clock cycles; minimum 10 cycles). The register is undefined when trace_mode is 01 or 11 ([CBEREG] 11.4.3).
  ;; BEHAVIOUR: A write goes to the initial value latch. A read returns the current count. Counters must not be read through MMIO in count trace or occurrence modes ([CBEREG] 11.4.4).
  (#x509418 pm0-4 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] 11.4.4 pm0_4: performance_monitor_counter 0:31 (32-bit count, or two 16-bit counts at 0:15 and 16:31 for PM0 and PM4).
  ;; BEHAVIOUR: A write goes to the initial value latch. A read returns the current count. Counters must not be read through MMIO in count trace or occurrence modes ([CBEREG] 11.4.4).
  (#x509420 pm1-5 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] 11.4.4 pm1_5: performance_monitor_counter 0:31 (32-bit count, or two 16-bit counts at 0:15 and 16:31 for PM1 and PM5).
  ;; BEHAVIOUR: A write goes to the initial value latch. A read returns the current count. Counters must not be read through MMIO in count trace or occurrence modes ([CBEREG] 11.4.4).
  (#x509428 pm2-6 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] 11.4.4 pm2_6: performance_monitor_counter 0:31 (32-bit count, or two 16-bit counts at 0:15 and 16:31 for PM2 and PM6).
  ;; BEHAVIOUR: A write goes to the initial value latch. A read returns the current count. Counters must not be read through MMIO in count trace or occurrence modes ([CBEREG] 11.4.4).
  (#x509430 pm3-7 4 #x00000000 :rw #xFFFFFFFF) ; [CBEREG] 11.4.4 pm3_7: performance_monitor_counter 0:31 (32-bit count, or two 16-bit counts at 0:15 and 16:31 for PM3 and PM7).
  (#x509438 pm-start-stop 4 #x00000000 :wo #xFFFF8000) ; [CBEREG] 11.4.5 pm_start_stop: Trigger0_start 0, Trigger1_start 1, Trigger2_start 2, Trigger3_start 3, PPU_SPR_trigger_1_start 4, Event_1_start 5, PPU_th0_bookmark_start 6, PPU_th1_bookmark_start 7, Trigger0_stop 8, Trigger1_stop 9, Trigger2_stop 10, Trigger3_stop 11, PPU_SPR_trigger_2_stop 12, Event_2_stop 13, PPU_th0_bookmark_stop 14, PPU_th1_bookmark_stop 15, restart_enable 16; reserved 17:31.
  (#x509440 pm0-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm0_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509448 pm1-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm1_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509450 pm2-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm2_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509458 pm3-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm3_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509460 pm4-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm4_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509468 pm5-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm5_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509470 pm6-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm6_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  (#x509478 pm7-control 4 #x00000000 :wo #xFFC00000) ; [CBEREG] 11.4.6 pm7_control: counter_input_multiplexer 0:5, input_control 6, polarity 7, count_cycles 8, count_enable 9; reserved 10:31.
  ;; Power management registers at BE_MMIO_Base + x'509880' ([CBEREG] Table 11-1)
  ;; BEHAVIOUR: Override bit 56 is reset to 0 by hardware after the update completes. Curr_Slow_n (bits 57:59) cannot change until the matching PMSR bits match it. Setting bit 56 can cause a slow mode transition ([CBEREG] 11.5.1).
  (#x509880 pmcr 8 #x0000000000000000 :rw #x1000001FF) ; [CBEREG] 11.5.1 PMCR: PPE_pause 31, Slow_Mode_Seq_Select 55, Current_Slow_Mode_Override 56, Curr_Slow_n 57:59, Slow_Mode_Pause_Ctrl 60, Next_Slow_n 61:63; reserved 0:30, 32:54. Note: the manual gives the bits 0:30 and 32:54 as reserved.
  ;; BEHAVIOUR: Status of the Cell BE slow (n) state. A PMCR slow mode setting cannot change until the matching PMSR bits match it ([CBEREG] 11.5.1, 11.5.2).
  (#x509888 pmsr 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.5.2 PMSR: PPE_pause 31, BE_Slow_n 61:63; reserved 0:30, 32:60.
  ;; Thermal management registers at BE_MMIO_Base + x'509800' ([CBEREG] Table 11-1)
  ;; BEHAVIOUR: If the sensor is not tracking, it reports 0. The temperature is that of an earlier point in time ([CBEREG] 11.6.1).
  (#x509800 ts-ctsr1 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.6.1 TS_CTSR1: Cur_7 2:7, Cur_6 10:15, Cur_5 18:23, Cur_4 26:31, Cur_3 34:39, Cur_2 42:47, Cur_1 50:55, Cur_0 58:63 (sensors in SPE 7 to SPE 0); reserved 0:1, 8:9, 16:17, 24:25, 32:33, 40:41, 48:49, 56:57.
  ;; BEHAVIOUR: If the sensor is not tracking, it reports 0. The temperature is that of an earlier point in time ([CBEREG] 11.6.2).
  (#x509808 ts-ctsr2 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.6.2 TS_CTSR2: Cur_9 26:31 (adjacent to the linear thermal sensor), Cur_8 58:63 (in the PPU); reserved 0:25, 32:57.
  ;; BEHAVIOUR: Reading this register makes the TMCU copy the current temperature of each sensor into it. The TMCU then tracks the maximum from that point. Each register is independent ([CBEREG] 11.6.2, closing paragraph).
  (#x509810 ts-mtsr1 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.6.3 TS_MTSR1: Max_7 2:7, Max_6 10:15, Max_5 18:23, Max_4 26:31, Max_3 34:39, Max_2 42:47, Max_1 50:55, Max_0 58:63 (sensors in SPE 7 to SPE 0); reserved 0:1, 8:9, 16:17, 24:25, 32:33, 40:41, 48:49, 56:57.
  ;; BEHAVIOUR: Reading this register makes the TMCU copy the current temperature of each sensor into it. The TMCU then tracks the maximum from that point. Each register is independent ([CBEREG] 11.6.2, closing paragraph).
  (#x509818 ts-mtsr2 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 11.6.4 TS_MTSR2: Max_9 26:31 (adjacent to the linear thermal sensor), Max_8 58:63 (in the PPU); reserved 0:25, 32:57.
  (#x509820 ts-itr1 8 #x0000000000000000 :rw #x3F3F3F3F3F3F3F3F) ; [CBEREG] 11.6.5 TS_ITR1: IntTemp_7 2:7, IntTemp_6 10:15, IntTemp_5 18:23, IntTemp_4 26:31, IntTemp_3 34:39, IntTemp_2 42:47, IntTemp_1 50:55, IntTemp_0 58:63; reserved 0:1, 8:9, 16:17, 24:25, 32:33, 40:41, 48:49, 56:57.
  (#x509828 ts-itr2 8 #x0000000000000000 :rw #x3F0000003F) ; [CBEREG] 11.6.6 TS_ITR2: IntTemp_9 26:31, IntTemp_8 58:63; reserved 0:25, 32:57.
  (#x509830 ts-gitr 8 #x0000000000000000 :rw #x3F) ; [CBEREG] 11.6.7 TS_GITR: GIntTemp 58:63 (global interrupt temperature level for all sensors); reserved 0:57.
  ;; BEHAVIOUR: Hardware sets the status bits, and each bit stays set until privileged software resets it by writing 1 to that bit. If the interrupt condition is still met when a bit is reset, the bit remains set ([CBEREG] 11.6.8, programming note).
  (#x509838 ts-isr 8 #x0000000000000000 :rw #x103FF000003FF) ; [CBEREG] 11.6.8 TS_ISR: Gb 15 (digital sensor global below threshold), Gx 22:31 (global threshold, sensor 9 at 22 to sensor 0 at 31), Sx 54:63 (threshold, sensor 9 at 54 to sensor 0 at 63); reserved 0:14, 16:21, 32:53.
  (#x509840 ts-imr 8 #x0000000000000000 :rw #x703FF03FF03FF) ; [CBEREG] 11.6.9 TS_IMR: Cgb 13 (mask for global below threshold), A 14 (assert the system controller Attention signal when Gb or any Gx bit is set), BG 15 (direction for global threshold), Cx 22:31 (mask for global threshold, sensor 9 to 0), reserved 16:21, Bx 38:47 (direction for threshold, sensor 9 to 0), Mx 54:63 (mask for threshold, sensor 9 to 0); reserved 0:12, 32:37, 48:53.
  (#x509848 tm-cr1 8 #x0000000000000000 :rw #x707070707070707) ; [CBEREG] 11.6.10 TM_CR1: Cntl_7 5:7, Cntl_6 13:15, Cntl_5 21:23, Cntl_4 29:31, Cntl_3 37:39, Cntl_2 45:47, Cntl_1 53:55, Cntl_0 61:63 (thermal management control for the sensors in SPE 7 to SPE 0; same encoding for each: 0xx throttling disabled, 100 normal, 101 always throttled, 110 SPE stop safety disabled, 111 always throttled and core stop disabled); reserved 0:4, 8:12, 16:20, 24:28, 32:36, 40:44, 48:52, 56:60.
  (#x509850 tm-cr2 8 #x0000000000000000 :rw #x7) ; [CBEREG] 11.6.11 TM_CR2: Cntl_8 61:63 (thermal management control for the PPE sensor, same encoding as Cntl_7); reserved 0:60.
  (#x509858 tm-simr 8 #x0000000000000000 :rw #x1F) ; [CBEREG] 11.6.12 TM_SIMR: T 59 (thermal management interrupt), S 60 (system error interrupt), H 61 (hypervisor decrementer interrupt), D 62 (decrementer interrupt), E 63 (external interrupt); each set to 1 exits the PPE throttling state; reserved 0:58.
  (#x509860 tm-tpr 8 #x0000000000000000 :rw #x3F3F3F003F3F3F) ; [CBEREG] 11.6.13 TM_TPR: FullThrottlePPE 10:15, ThrottlePPE 18:23, EndThrottlePPE 26:31, FullThrottleSPE 42:47, ThrottleSPE 50:55, EndThrottleSPE 58:63; reserved 0:9, 16:17, 24:25, 32:41, 48:49, 56:57.
  (#x509868 tm-str1 8 #x0000000000000000 :rw #x1F1F1F1F1F1F1F1F) ; [CBEREG] 11.6.14 TM_STR1: StopCore_7 3:7, StopCore_6 11:15, StopCore_5 19:23, StopCore_4 27:31, StopCore_3 35:39, StopCore_2 43:47, StopCore_1 51:55, StopCore_0 59:63 (a setting of 0 disables dynamic throttling of the core; the core stop safety stays on); reserved 0:2, 8:10, 16:18, 24:26, 32:34, 40:42, 48:50, 56:58.
  (#x509870 tm-str2 8 #x0000000000000000 :rw #x1F) ; [CBEREG] 11.6.15 TM_STR2: StopCore_8 59:63 (the PPE; a setting of 0 disables dynamic throttling); reserved 0:58.
  (#x509878 tm-tsr 8 #x0000000000000000 :rw #xF0000000F) ; [CBEREG] 11.6.16 TM_TSR: ScalePPE 28:31 (0 = no scale of the PPE stop and run time; 1 to 15 scale up at the throttle high temperature), ScaleSPE 60:63 (the same for the SPEs); reserved 0:27, 32:59. Setting both StopCore and Scale to 0 disables throttling.
  ;; Time base register at BE_MMIO_Base + x'509890' ([CBEREG] Table 11-1)
  ;; BEHAVIOUR: A Timebase_setting of x'00' (the POR default) means that the LFSR is not counting. When Timebase_mode is 1 (external time base sync), bits 55:63 have no effect ([CBEREG] 11.6.17).
  (#x509890 tbr 8 #x0000000000000000 :rw #x1FF) ; [CBEREG] 11.6.17 TBR: Timebase_mode 55 (0 internal, 1 external time base sync), Timebase_setting 56:63 (internal reference clock divider, based on an LFSR); reserved 0:54.

;; ---- the MIC and the TKM ([CBEREG] 7, 8)
  ;; Offsets are full offsets from BE_MMIO_Base. Table 7-1 and Table 8-1 give offsets from the start of the shared
  ;; MIC and TKM space (x'50A000'); each register section gives "Hex Offset From x'50Axxx' BE_MMIO_Base", which is
  ;; the same value. The MIC entries follow Table 7-1 and the TKM entries follow Table 8-1.
  ;; Widths: every register is 64 bits (8 bytes) except MIC_XIO_PTCal_Data_n, which Table 7-1 gives as 128 bits (16 bytes).
  ;; Masks are MSB-0 (bit 0 is the most significant), computed with msb0mask.py.
  ;; MIC at BE_MMIO_Base + x'50A000' ([CBEREG] Table 7-1, sections 7.2 to 7.7)
  (#x50A040 mic-ctl-cnfg2 8 #x0000000000000000 :rw #xFF80000000000000) ; [CBEREG] 7.2.1 MIC_Ctl_Cnfg2: AuxTr_Enable 0, AuxTrc_GRF 1, FPath_Enable 2, WMask_Enable 3, Single_Thread 4, Disable_HiPri_R 5, Disable_Pwr_Sav 6, Disable_Aux_Trc_Wrap 7, Enable_Aux_Trc_Wrp_Intrpt 8
  (#x50A050 mic-aux-trc-base 8 #x0000000000000000 :rw #x0000000FFFFFFF80) ; [CBEREG] 7.2.2 MIC_Aux_Trc_Base: AUX_BASE 28:56
  ;; BEHAVIOUR: [CBEREG] 7.2.3 MIC_Aux_Trc_Max_Addr: when the current address matches this maximum, the command has gone to the CTL subunit, a write's data has gone to the DF subunit, and the current address resets to the base address.
  (#x50A058 mic-aux-trc-max-addr 8 #x0000000000000000 :rw #x0000000FFFFFFF80) ; [CBEREG] 7.2.3 MIC_Aux_Trc_Max_Addr: AUX_MAX 28:56
  ;; BEHAVIOUR: [CBEREG] 7.2.4 MIC_Aux_Trc_Cur_Addr: with Read_Write (27) set to 1, the read is sent to memory when this register is written; the register increments after every access to memory.
  (#x50A060 mic-aux-trc-cur-addr 8 #x0000000000000000 :rw #x0000001FFFFFFF80) ; [CBEREG] 7.2.4 MIC_Aux_Trc_Cur_Addr: Read_Write 27, CUR_ADR 28:56
  ;; BEHAVIOUR: [CBEREG] 7.2.5 MIC_Aux_Trc_Grf_Addr: the register itself does not auto-increment; GRFWrtAdr, set when this register is written, increments when data is stored in the data array.
  (#x50A068 mic-aux-trc-grf-addr 8 #x0000000000000000 :rw #x00000000801F0000) ; [CBEREG] 7.2.5 MIC_Aux_Trc_Grf_Addr: ECC 32, GRF_ADR 43:47
  ;; BEHAVIOUR: [CBEREG] 7.2.6 MIC_Aux_Trc_Grf_Data: MIC_Ctl_Cnfg2[1] must be set to 1 to read this register; with AuxTrc_GRF on, [CBEREG] 7.2.1 says to read it twice for the current GRF address.
  (#x50A070 mic-aux-trc-grf-data 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 7.2.6 MIC_Aux_Trc_Grf_Data: DW0 0:31, DW1 32:63
  (#x50A080 mic-ctl-cnfg-0 8 #x0000000000000000 :rw #xF000000000000000) ; [CBEREG] 7.2.7 MIC_Ctl_Cnfg_0: Disable_Power_Sav 0, Disable_Spec_Read 1, Enable_Half_Op 2, AUX_TRACE_16BUF 3
  (#x50A1C0 mic-ctl-cnfg-1 8 #x0000000000000000 :rw #xF000000000000000) ; [CBEREG] 7.2.7 MIC_Ctl_Cnfg_1: Disable_Power_Sav 0, Disable_Spec_Read 1, Enable_Half_Op 2, AUX_TRACE_16BUF 3
  ;; BEHAVIOUR: [CBEREG] 7.2.8 MIC_Slow_Fast_Timer_0: a write stores bits 9:17 only; a read returns the Slow Mode Current Timer (0:8), the Slow Mode N/20 Timer (9:17) and the Slow Mode Next Timer (18:26).
  (#x50A090 mic-slow-fast-timer-0 8 #x0000000000000000 :rw #x007FC00000000000) ; [CBEREG] 7.2.8 MIC_Slow_Fast_Timer_0: Slow_Mode_0 9, Slow_Mode_Timer_N20 10:17
  ;; BEHAVIOUR: [CBEREG] 7.2.8 MIC_Slow_Fast_Timer_1: a write stores bits 9:17 only; a read returns the Slow Mode Current Timer (0:8), the Slow Mode N/20 Timer (9:17) and the Slow Mode Next Timer (18:26).
  (#x50A1D0 mic-slow-fast-timer-1 8 #x0000000000000000 :rw #x007FC00000000000) ; [CBEREG] 7.2.8 MIC_Slow_Fast_Timer_1: Slow_Mode_0 9, Slow_Mode_Timer_N20 10:17
  ;; BEHAVIOUR: [CBEREG] 7.2.9 MIC_Slow_Next_Timer_0: write-only bit 27 (Commit_Next_Timer_0) commits Slow_Mode_1 (18) and Slow_Mode_Timer (19:26); a read returns the current timers in bits 0:17.
  (#x50A098 mic-slow-next-timer-0 8 #x0000000000000000 :rw #x00003FF000000000) ; [CBEREG] 7.2.9 MIC_Slow_Next_Timer_0: Slow_Mode_1 18, Slow_Mode_Timer 19:26, Commit_Next_Timer_0 27
  ;; BEHAVIOUR: [CBEREG] 7.2.9 MIC_Slow_Next_Timer_1: write-only bit 27 (Commit_Next_Timer_0) commits Slow_Mode_1 (18) and Slow_Mode_Timer (19:26); a read returns the current timers in bits 0:17.
  (#x50A1D8 mic-slow-next-timer-1 8 #x0000000000000000 :rw #x00003FF000000000) ; [CBEREG] 7.2.9 MIC_Slow_Next_Timer_1: Slow_Mode_1 18, Slow_Mode_Timer 19:26, Commit_Next_Timer_0 27
  (#x50A0A0 mic-calibration-addr-0 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFF80) ; [CBEREG] 7.2.10 MIC_Calibration_Addr_0: Calib_Valid 0, Calib_Addr_Start 1:28, Calib_Addr_End 29:56
  (#x50A1E0 mic-calibration-addr-1 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFF80) ; [CBEREG] 7.2.10 MIC_Calibration_Addr_1: Calib_Valid 0, Calib_Addr_Start 1:28, Calib_Addr_End 29:56
  ;; BEHAVIOUR: [CBEREG] 7.2.11 MIC_TM_Threshold_0: a write of 1 to ResetTMCounters (30) resets the token manager counters; a read always returns 0.
  (#x50A0A8 mic-tm-threshold-0 8 #x0000000000000000 :rw #xFFFFFFFE00000000) ; [CBEREG] 7.2.11 MIC_TM_Threshold_0: Read_Thresh_Lev1 0:4, Read_Thresh_Lev2 5:9, Read_Thresh_Lev3 10:14, Write_Thresh_Lev1 15:19, Write_Thresh_Lev2 20:24, Write_Thresh_Lev3 25:29, ResetTMCounters 30
  ;; BEHAVIOUR: [CBEREG] 7.2.11 MIC_TM_Threshold_1: a write of 1 to ResetTMCounters (30) resets the token manager counters; a read always returns 0.
  (#x50A1E8 mic-tm-threshold-1 8 #x0000000000000000 :rw #xFFFFFFFE00000000) ; [CBEREG] 7.2.11 MIC_TM_Threshold_1: Read_Thresh_Lev1 0:4, Read_Thresh_Lev2 5:9, Read_Thresh_Lev3 10:14, Write_Thresh_Lev1 15:19, Write_Thresh_Lev2 20:24, Write_Thresh_Lev3 25:29, ResetTMCounters 30
  (#x50A0B0 mic-que-burstsize-0 8 #x0000000000000000 :rw #xFFC0000000000000) ; [CBEREG] 7.2.12 MIC_Que_BurstSize_0: ReadQ_BurstSize 0:4, WriteQ_BurstSize 5:9
  (#x50A1F0 mic-que-burstsize-1 8 #x0000000000000000 :rw #xFFC0000000000000) ; [CBEREG] 7.2.12 MIC_Que_BurstSize_1: ReadQ_BurstSize 0:4, WriteQ_BurstSize 5:9
  (#x50A0C0 mic-dev-cfg-0 8 #x0000000000000000 :rw #xFFFFFE0000000000) ; [CBEREG] 7.3.1 MIC_Dev_Cfg_0: Num_Int_Banks 0:1, PDWidth 2:7, Dev_PS 8:11, BLength 12, SC_SR1_Map 13:17, SC_SR0_Map 18:22
  (#x50A180 mic-dev-cfg-1 8 #x0000000000000000 :rw #xFFFFFE0000000000) ; [CBEREG] 7.3.1 MIC_Dev_Cfg_1: Num_Int_Banks 0:1, PDWidth 2:7, Dev_PS 8:11, BLength 12, SC_SR1_Map 13:17, SC_SR0_Map 18:22
  ;; PS3: 128 MB a channel (be.lisp)
  (#x50A0C8 mic-mem-cfg-0 8 #x00C0000000000000 :rw #xFFF0000000000000) ; [CBEREG] 7.3.2 MIC_Mem_Cfg_0: MemSize 0:9, ER_Dis 10, Disable_APGen 11
  ;; PS3: 128 MB a channel (be.lisp)
  (#x50A188 mic-mem-cfg-1 8 #x00C0000000000000 :rw #xFFF0000000000000) ; [CBEREG] 7.3.2 MIC_Mem_Cfg_1: MemSize 0:9, ER_Dis 10, Disable_APGen 11
  (#x50A0D0 mic-trcd-pchg-0 8 #x0000000000000000 :rw #xFFFFFFFFFFF00000) ; [CBEREG] 7.3.3 MIC_Trcd_Pchg_0: tRCD_R 0:3, tRCD_W 4:7, RPrecharge 8:12, WPrecharge 13:17, tPM0 18:23, tPM_CALZ 24:28, tPM_CALC 29:33, tCALZE 34:38, tCALCE 39:43
  (#x50A190 mic-trcd-pchg-1 8 #x0000000000000000 :rw #xFFFFFFFFFFF00000) ; [CBEREG] 7.3.3 MIC_Trcd_Pchg_1: tRCD_R 0:3, tRCD_W 4:7, RPrecharge 8:12, WPrecharge 13:17, tPM0 18:23, tPM_CALZ 24:28, tPM_CALC 29:33, tCALZE 34:38, tCALCE 39:43
  (#x50A0D8 mic-cmd-dur-0 8 #x0000000000000000 :rw #xFFF0000000000000) ; [CBEREG] 7.3.4 MIC_Cmd_Dur_0: ERCTR 0:5, ERCTW 6:11
  (#x50A198 mic-cmd-dur-1 8 #x0000000000000000 :rw #xFFF0000000000000) ; [CBEREG] 7.3.4 MIC_Cmd_Dur_1: ERCTR 0:5, ERCTW 6:11
  (#x50A0E0 mic-cmd-spc-0 8 #x0000000000000000 :rw #xFFFFFFFFF0000000) ; [CBEREG] 7.3.5 MIC_Cmd_Spc_0: RTW_ComIntvl 0:4, WTR_ComIntvl_SB 5:9, WTR_ComIntvl_OB 10:14, WTR_Same_Ctr 15:21, LCASCR 22:25, LCASCW 26:29, RowPrechDiff 30:34, tWR_D_NR 35
  (#x50A1A0 mic-cmd-spc-1 8 #x0000000000000000 :rw #xFFFFFFFFF0000000) ; [CBEREG] 7.3.5 MIC_Cmd_Spc_1: RTW_ComIntvl 0:4, WTR_ComIntvl_SB 5:9, WTR_ComIntvl_OB 10:14, WTR_Same_Ctr 15:21, LCASCR 22:25, LCASCW 26:29, RowPrechDiff 30:34, tWR_D_NR 35
  (#x50A0E8 mic-df-ctl-0 8 #x0000000000000000 :rw #xFFFFFFE000000000) ; [CBEREG] 7.3.6 MIC_DF_Ctl_0: LDLValue 0:4, ELDLValue 5:9, RCDLValue 10:14, MvWrDelay 15:20, MvRdDelay 21:26
  (#x50A1A8 mic-df-ctl-1 8 #x0000000000000000 :rw #xFFFFFFE000000000) ; [CBEREG] 7.3.6 MIC_DF_Ctl_1: LDLValue 0:4, ELDLValue 5:9, RCDLValue 10:14, MvWrDelay 15:20, MvRdDelay 21:26
  ;; BEHAVIOUR: [CBEREG] 7.4.1 MIC_XIO_PTCal_Data_0: the register is loaded by MIC_DF_Config bits 16:17 (PTCal_Data_Select, [CBEREG] 7.6.1), which select the half to write. Width is 16 bytes (Table 7-1 says 128 bits; the section header says 64 bits).
  (#x50A0F0 mic-xio-ptcal-data-0 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 7.4.1 MIC_XIO_PTCal_Data_0 (64 bits as its section gives; Table 7-1 says 128, but MIC_Ecc_Addr_0 is 8 bytes on): PTCal_Data_A0 0:7, A1 8:15, A2 16:23, A3 24:31, B0 32:39, B1 40:47, B2 48:55, B3 56:63, C0 64:71, C1 72:79, C2 80:87, C3 88:95, Sel_Byte0 96:98, Sel_Byte1 99:101, Sel_Byte2 102:104, Sel_Byte3 105:107, Sel_Byte4 108:110, Sel_Byte5 111:113, Sel_Byte6 114:116, Sel_Byte7 117:119, Sel_Byte8 120:122
  ;; BEHAVIOUR: [CBEREG] 7.4.1 MIC_XIO_PTCal_Data_1: the register is loaded by MIC_DF_Config bits 16:17 (PTCal_Data_Select, [CBEREG] 7.6.1), which select the half to write. Width is 16 bytes (Table 7-1 says 128 bits; the section header says 64 bits).
  (#x50A1B0 mic-xio-ptcal-data-1 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF) ; [CBEREG] 7.4.1 MIC_XIO_PTCal_Data_1 (64 bits, as _0): PTCal_Data_A0 0:7, A1 8:15, A2 16:23, A3 24:31, B0 32:39, B1 40:47, B2 48:55, B3 56:63, C0 64:71, C1 72:79, C2 80:87, C3 88:95, Sel_Byte0 96:98, Sel_Byte1 99:101, Sel_Byte2 102:104, Sel_Byte3 105:107, Sel_Byte4 108:110, Sel_Byte5 111:113, Sel_Byte6 114:116, Sel_Byte7 117:119, Sel_Byte8 120:122
  ;; BEHAVIOUR: [CBEREG] 7.4.2 MIC_Ecc_Addr_0: the address and syndrome of an ECC error are captured by hardware; the ParErr1, ParErr2 and Rsvd_I latch bits reset to zero when an error is captured.
  (#x50A0F8 mic-ecc-addr-0 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFF0) ; [CBEREG] 7.4.2 MIC_Ecc_Addr_0: MemAdrECC 0:34, Syndrome 35:42, ParErr1 43:47, Rsvd_I 48:50, ParErr2 51:55, Rsvd_I 56:58, DataToSRAM 59
  ;; BEHAVIOUR: [CBEREG] 7.4.2 MIC_Ecc_Addr_1: the address and syndrome of an ECC error are captured by hardware; the ParErr1, ParErr2 and Rsvd_I latch bits reset to zero when an error is captured.
  (#x50A1B8 mic-ecc-addr-1 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFF0) ; [CBEREG] 7.4.2 MIC_Ecc_Addr_1: MemAdrECC 0:34, Syndrome 35:42, ParErr1 43:47, Rsvd_I 48:50, ParErr2 51:55, Rsvd_I 56:58, DataToSRAM 59
  ;; BEHAVIOUR: [CBEREG] 7.5.1 Yreg_YRAC_Dta_0: a write with R (3) = 0 starts an XIO cell register write to XIO_Addr (4:15) with XIO_Data (16:31); a write with R = 1 sets the address for a read, and a read returns the XIO_Data after one access of four PClks.
  (#x50A100 yreg-yrac-dta-0 8 #x0000000000000000 :rw #x1FFFFFFF00000000) ; [CBEREG] 7.5.1 Yreg_YRAC_Dta_0: R 3, XIO_Addr 4:15, XIO_Data 16:31
  ;; BEHAVIOUR: [CBEREG] 7.5.1 Yreg_YRAC_Dta_1: a write with R (3) = 0 starts an XIO cell register write to XIO_Addr (4:15) with XIO_Data (16:31); a write with R = 1 sets the address for a read, and a read returns the XIO_Data after one access of four PClks.
  (#x50A140 yreg-yrac-dta-1 8 #x0000000000000000 :rw #x1FFFFFFF00000000) ; [CBEREG] 7.5.1 Yreg_YRAC_Dta_1: R 3, XIO_Addr 4:15, XIO_Data 16:31
  ;; BEHAVIOUR: [CBEREG] 7.5.2 Yreg_YDRAM_Dta_0: a write with SCMD 00 (SDW) or 01 (SBW) starts an XDR DRAM serial write; a read starts a serial transaction and returns SCMD, SID and SADR, and its data is unreliable.
  (#x50A108 yreg-ydram-dta-0 8 #x0000000000000000 :wo #x3F3FFFFF00000000) ; [CBEREG] 7.5.2 Yreg_YDRAM_Dta_0: SCMD 2:3, XIO_Adr 4:7, SID 10:15, SADR 16:23, VAL 24:31
  ;; BEHAVIOUR: [CBEREG] 7.5.2 Yreg_YDRAM_Dta_1: a write with SCMD 00 (SDW) or 01 (SBW) starts an XDR DRAM serial write; a read starts a serial transaction and returns SCMD, SID and SADR, and its data is unreliable.
  (#x50A148 yreg-ydram-dta-1 8 #x0000000000000000 :wo #x3F3FFFFF00000000) ; [CBEREG] 7.5.2 Yreg_YDRAM_Dta_1: SCMD 2:3, XIO_Adr 4:7, SID 10:15, SADR 16:23, VAL 24:31
  ;; BEHAVIOUR: [CBEREG] 7.5.3 MIC_Yreg_Stat_0: every field in bits 0:21 is read only, so the mask is 0; ErrCap (32:63) copies Yreg_YDRAM_Dta or Yreg_YRAC_Dta when bit 9 or bit 10 is set. Table 7-1 gives the access as R/W.
  (#x50A110 mic-yreg-stat-0 8 #x0000000000000000 :rw #x0000000000000000) ; [CBEREG] 7.5.3 MIC_Yreg_Stat_0: WrXIO 0, WrXDRDRAM 1, WrStat 2, RdXIO 3, RdXDRDRAM 4, RdStat 5, InitBusy 6, PAT_ENA 7, SeqIdle 8, XDRDRAMRegErr 9, XIORegErr 10, ReadErr 11, PatType 12:14, Frzn 15, SlwMod 16, RefPend 17, tReg_reset 18, Reg_Reset 19, PTCal 20, QueEmpty 21, ErrCap 32:63
  ;; BEHAVIOUR: [CBEREG] 7.5.3 MIC_Yreg_Stat_1: every field in bits 0:21 is read only, so the mask is 0; ErrCap (32:63) copies Yreg_YDRAM_Dta or Yreg_YRAC_Dta when bit 9 or bit 10 is set. Table 7-1 gives the access as R/W.
  (#x50A150 mic-yreg-stat-1 8 #x0000000000000000 :rw #x0000000000000000) ; [CBEREG] 7.5.3 MIC_Yreg_Stat_1: WrXIO 0, WrXDRDRAM 1, WrStat 2, RdXIO 3, RdXDRDRAM 4, RdStat 5, InitBusy 6, PAT_ENA 7, SeqIdle 8, XDRDRAMRegErr 9, XIORegErr 10, ReadErr 11, PatType 12:14, Frzn 15, SlwMod 16, RefPend 17, tReg_reset 18, Reg_Reset 19, PTCal 20, QueEmpty 21, ErrCap 32:63
  ;; BEHAVIOUR: [CBEREG] 7.5.4 Yreg_Init_Ctl_0: ReVal (8), UnFrz (10), SetPatMrkr (11), ResetPatMrkr (12) and UnFrzCmd (13) start one action on a single write and read back 0; ResetInit, DisableCal, WDSL, WrToRd, InitMode, FrzCmd and XIOReset stay set until written 0.
  (#x50A118 yreg-init-ctl-0 8 #x0000000000000000 :rw #x3FFF000000000000) ; [CBEREG] 7.5.4 Yreg_Init_Ctl_0: RefOnlyDisable 2, ResetInit 3, DisableCal 4, WDSL 5, WrToRd 6, InitMode 7, ReVal 8, FrzCmd 9, UnFrz 10, SetPatMrkr 11, ResetPatMrkr 12, UnFrzCmd 13, XIOReset 14, WDSLCLH 15
  ;; BEHAVIOUR: [CBEREG] 7.5.4 Yreg_Init_Ctl_1: ReVal (8), UnFrz (10), SetPatMrkr (11), ResetPatMrkr (12) and UnFrzCmd (13) start one action on a single write and read back 0; ResetInit, DisableCal, WDSL, WrToRd, InitMode, FrzCmd and XIOReset stay set until written 0.
  (#x50A158 yreg-init-ctl-1 8 #x0000000000000000 :rw #x3FFF000000000000) ; [CBEREG] 7.5.4 Yreg_Init_Ctl_1: RefOnlyDisable 2, ResetInit 3, DisableCal 4, WDSL 5, WrToRd 6, InitMode 7, ReVal 8, FrzCmd 9, UnFrz 10, SetPatMrkr 11, ResetPatMrkr 12, UnFrzCmd 13, XIOReset 14, WDSLCLH 15
  (#x50A120 yreg-init-cnts-0 8 #x0000000000000000 :rw #xFF80000000000000) ; [CBEREG] 7.5.5 Yreg_Init_Cnts_0: RclkEn 0, TClkEn 1, DisRecErr 2, tPMT_Value 3:6, Use_RC_For_PTCal 7, DynClkEna 8
  (#x50A160 yreg-init-cnts-1 8 #x0000000000000000 :rw #xFF80000000000000) ; [CBEREG] 7.5.5 Yreg_Init_Cnts_1: RclkEn 0, TClkEn 1, DisRecErr 2, tPMT_Value 3:6, Use_RC_For_PTCal 7, DynClkEna 8
  (#x50A130 mic-ptcal-adr-0 8 #x0000000000000000 :rw #xFFFFFFF000000000) ; [CBEREG] 7.5.6 MIC_PTCal_Adr_0: PTCal_Address 0:27
  (#x50A170 mic-ptcal-adr-1 8 #x0000000000000000 :rw #xFFFFFFF000000000) ; [CBEREG] 7.5.6 MIC_PTCal_Adr_1: PTCal_Address 0:27
  (#x50A200 mic-ref-scb 8 #x0000000000000000 :rw #xFFFFFFF800000000) ; [CBEREG] 7.5.7 MIC_Ref_Scb: Refresh_CLValue 0:12, ScrubCLValue 13:28
  ;; BEHAVIOUR: [CBEREG] 7.5.8 MIC_Exc: ZeroMem (0), RefAll (5) and FastScrub (7) clear themselves when the operation ends; once BeginRefresh (1) or BeginScrub (2) is written 1, it must always be written 1.
  (#x50A208 mic-exc 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] 7.5.8 MIC_Exc: ZeroMem 0, BeginRefresh 1, BeginScrub 2, BlockRefresh 3, Block_Scrub 4, RefAll 5, REFI_RefAll 6, FastScrub 7
  ;; BEHAVIOUR: [CBEREG] 7.5.9 MIC_Mnt_Cfg: a write that changes MemChsPop (13:14) must be followed by 200 NClks before another MIC command (read or write) appears on the EIB.
  ;; PS3: both channels populated (be.lisp)
  (#x50A210 mic-mnt-cfg 8 #x0006000000000000 :rw #xFFFE000000000000) ; [CBEREG] 7.5.9 MIC_Mnt_Cfg: 10TLValue 0:12, MemChsPop 13:14
  ;; BEHAVIOUR: [CBEREG] 7.6.1 MIC_DF_Config: PTCal_Data_Select (16:17) selects which half of MIC_XIO_PTCal_Data_0 or _1 is written by the next write of that register.
  (#x50A218 mic-df-config 8 #x0000000000000000 :rw #xFFFCC00000000000) ; [CBEREG] 7.6.1 MIC_DF_Config: Parity_Disable0 0, ECC_Disable0 1, Report_SingleBit0 2, Async_Delay0 3:6, Parity_Disable1 7, ECC_Disable1 8, Report_SingleBit1 9, Async_Delay1 10:13, PTCal_Data_Select 16:17
  ;; BEHAVIOUR: [CBEREG] 7.7.1 MIC_FIR: the MMIO_Reset (32:46) and MMIO_Set (48:62) fields change the FIR bits; a direct write needs MMIO_Reset all ones and MMIO_Set zero, a reset needs MMIO_Set zero, and a set needs MMIO_Reset all ones and the FIR field zero. POR value x'00000000_FFFE0000' (MMIO_Reset all ones).
  (#x50A230 mic-fir 8 #x00000000FFFE0000 :rw #xFFFEFFFEFFFEFFFE) ; [CBEREG] 7.7.1 MIC_FIR: MIC_FIR 0:14, Checkstop_Enable 16:30, MMIO_Reset 32:46, MMIO_Set 48:62
  (#x50A238 mic-fir-debug 8 #x0000000000000000 :rw #xFFFEFFFEFFC00000) ; [CBEREG] 7.7.2 MIC_FIR_Debug: Error_Mask 0:14, Recoverable_Error_Enable 16:30, Debug_Control 32:35, LFSR 36:41
  ;; TKM at BE_MMIO_Base + x'50A000' ([CBEREG] Table 8-1, section 8.2)
  ;; GAP: x'50AFC0' is Reserved in [CBEREG] Table 8-1 (x'FC0' Reserved). No register is there, so there is no entry.
  ;; BEHAVIOUR: [CBEREG] 8.2.1 TKM_MBAR: writing this register loads each RAG's memory rate decrementer with 8 plus its I field; the same load happens when a decrementer expires.
  (#x50AFC8 tkm-mbar 8 #x0000000000000000 :rw #x000000007FFFFFFF) ; [CBEREG] 8.2.1 TKM_MBAR: IMSB 33, PU 34:36, IU 37:39, P0 40:42, I0 43:45, P1 46:48, I1 49:51, P2 52:54, I2 55:57, P3 58:60, I3 61:63
  (#x50AFD0 tkm-ioif0-ar 8 #x0000000000000000 :rw #x3FFFFFFF3FFFFFFF) ; [CBEREG] 8.2.2 TKM_IOIF0_AR: IPU 2:4, IIU 5:7, IP0 8:10, II0 11:13, IP1 14:16, II1 17:19, IP2 20:22, II2 23:25, IP3 26:28, II3 29:31, OPU 34:36, OIU 37:39, OP0 40:42, OI0 43:45, OP1 46:48, OI1 49:51, OP2 52:54, OI2 55:57, OP3 58:60, OI3 61:63
  (#x50AFD8 tkm-ioif1-ar 8 #x0000000000000000 :rw #x3FFFFFFF3FFFFFFF) ; [CBEREG] 8.2.3 TKM_IOIF1_AR: IPU 2:4, IIU 5:7, IP0 8:10, II0 11:13, IP1 14:16, II1 17:19, IP2 20:22, II2 23:25, IP3 26:28, II3 29:31, OPU 34:36, OIU 37:39, OP0 40:42, OI0 43:45, OP1 46:48, OI1 49:51, OP2 52:54, OI2 55:57, OP3 58:60, OI3 61:63
  (#x50AFE0 tkm-pr 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 8.2.4 TKM_PR: RUEr 30:33, RU0Vr 34:36, RU1Vr 37:38, RU2V3 39, R0Er 40:42, R01Vr 43:44, R02V3 45, R1Er 46:48, R10Vr 49:50, R12V3 51, R2Er 52:54, R20Vr 55:56, R21V3 57, R3Er 58:60, R30Vr 61:62, R31V2 63
  ;; BEHAVIOUR: [CBEREG] 8.2.5 TKM_IS: a read does not change the bits; a bit is set when feedback shows its command queue is full, stays set until software writes 1 to it, and then clears.
  (#x50AFE8 tkm-is 8 #x0000000000000000 :rw #x000000000000001F) ; [CBEREG] 8.2.5 TKM_IS: M 59, I0 60, O0 61, I1 62, O1 63
  (#x50AFF0 tkm-pmcr 8 #x0000000000000000 :rw #x001FFFFF0FFFFFFF) ; [CBEREG] 8.2.6 TKM_PMCR: Perf_Act_En 11, Group_A_Select 12:16, Group_B_Select 17:21, Group_C_Select 22:26, Group_D_Select 27:31, WT_Trace_Act 36:37, WT_Trace_Enable 38:53, Trigger_Select 54:57, Trigger_En_Gnt 58, Trigger_En_Req 59, Trigger_Out_Mux 60:63

;; ---- the IOC, the BIC and the EIB ([CBEREG] 4, 5, 9, 10)
  ;; Offsets are full: each is BE_MMIO_Base + the value shown. Tables 4-1, 5-1, 10-1 give
  ;; offsets from the start of the unit space (x'511nnn' or x'510nnn'); each register page gives
  ;; the full "Hex Offset From BE_MMIO_Base", and that value is used here. Table 9-1 gives
  ;; full offsets (x'513nnn'). Each entry: (offset name width reset access mask).
  ;; Mask: the bits a write keeps (implemented fields), MSB-0 per [CBEREG].
  ;; BIC NClk (x'511000' BIC 0 NClk, x'511400' BIC 1 NClk): no register table in this
  ;; edition ([CBEREG] Table 1-3 gives the areas only; Table A-4 lists the BClk registers).
  ;; IOC I/O Command at BE_MMIO_Base + x'511C00' ([CBEREG] Table 4-1)
  (#x511C00 ioc-iocmd-cfg 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFC) ; [CBEREG] 4.1 IOC_IOCmd_Cfg: IOC_Timeout 0:15, TE 16, TK 17, RMW 18, SXT 19, Node_ID0 20, IOID0 21:31, CVCID0 32:34, IR0 35, E0 36, Node_ID1 37, IOID1 38:48, CVCID1 49:51, IR1 52, E1 53, StarveCnt1 54:57, AAR 58, AAA 59, NoAge 60, RdIntv 61; reserved 62:63
  (#x511C08 ioc-membaseaddr 8 #x0000000000000000 :rw #x000000003FFFFFFF) ; [CBEREG] 4.2 IOC_MemBaseAddr: MemBase 34:48, MemMask 49:63; reserved 0:33
  (#x511C10 ioc-baseaddr0 8 #x0000000000000000 :rw #x000003FF800007FF) ; [CBEREG] 4.3 IOC_BaseAddr0: BaseRealAddr 22:32, BaseReplaceAddr 53:63; reserved 0:21, 33:52 *(a gap: [CBEREG] gives no value)*
  (#x511C18 ioc-baseaddrmask0 8 #x0000000000000000 :rw #x800003FF80000000) ; [CBEREG] 4.4 IOC_BaseAddrMask0: E 0, Mask 22:32; reserved 1:21, 33:63 *(a gap: [CBEREG] gives no value)*
  (#x511C20 ioc-baseaddr1 8 #x0000000000000000 :rw #x000003FF800007FF) ; [CBEREG] 4.5 IOC_BaseAddr1: BaseRealAddr 22:32, BaseReplaceAddr 53:63; reserved 0:21, 33:52 *(a gap: [CBEREG] gives no value)*
  (#x511C28 ioc-baseaddrmask1 8 #x0000000000000000 :rw #x800003FF80000000) ; [CBEREG] 4.6 IOC_BaseAddrMask1: E 0, Mask 22:32; reserved 1:21, 33:63 *(a gap: [CBEREG] gives no value)*
  ;; BEHAVIOUR: Read only. Holds the IOIF0 and IOIF1 SRAM parity error fields ([CBEREG] 4.7). The manual does not give the trigger that updates it.
  (#x511C58 ioc-sram-parityerrcap 8 #x0000000000000000 :ro #x0000000000000000) ; [CBEREG] 4.7 IOC_SRAM_ParityErrCap: SRAM_ParErr0 0:8, IO_Dtag0 9:15, SRAM_Addr0 16:23, SRAM_ParErr1 24:32, IO_Dtag1 33:39, SRAM_Addr1 40:47; reserved 48:63
  (#x511C60 ioc-ioif0-quethshld 8 #x0000000000000000 :rw #x007F7F7F007F7F7F) ; [CBEREG] 4.8 IOC_IOIF0_QueThshld: T1IN 9:15, T2IN 17:23, T3IN 25:31, T1OUT 41:47, T2OUT 49:55, T3OUT 57:63; reserved 0:8, 16, 24, 32:40, 48, 56
  (#x511C68 ioc-ioif1-quethshld 8 #x0000000000000000 :rw #x007F7F7F007F7F7F) ; [CBEREG] 4.9 IOC_IOIF1_QueThshld: T1IN 9:15, T2IN 17:23, T3IN 25:31, T1OUT 41:47, T2OUT 49:55, T3OUT 57:63; reserved 0:8, 16, 24, 32:40, 48, 56
  ;; IOC Address Translation at BE_MMIO_Base + x'510000' ([CBEREG] Table 5-1)
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510000 iopt-cachedir-way0-set00 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 0): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510008 iopt-cachedir-way0-set01 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 1): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510010 iopt-cachedir-way0-set02 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 2): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510018 iopt-cachedir-way0-set03 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 3): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510020 iopt-cachedir-way0-set04 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 4): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510028 iopt-cachedir-way0-set05 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 5): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510030 iopt-cachedir-way0-set06 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 6): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510038 iopt-cachedir-way0-set07 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 7): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510040 iopt-cachedir-way0-set08 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 8): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510048 iopt-cachedir-way0-set09 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 9): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510050 iopt-cachedir-way0-set10 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 10): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510058 iopt-cachedir-way0-set11 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 11): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510060 iopt-cachedir-way0-set12 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 12): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510068 iopt-cachedir-way0-set13 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 13): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510070 iopt-cachedir-way0-set14 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 14): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510078 iopt-cachedir-way0-set15 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 15): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510080 iopt-cachedir-way0-set16 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 16): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510088 iopt-cachedir-way0-set17 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 17): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510090 iopt-cachedir-way0-set18 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 18): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510098 iopt-cachedir-way0-set19 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 19): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100A0 iopt-cachedir-way0-set20 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 20): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100A8 iopt-cachedir-way0-set21 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 21): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100B0 iopt-cachedir-way0-set22 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 22): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100B8 iopt-cachedir-way0-set23 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 23): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100C0 iopt-cachedir-way0-set24 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 24): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100C8 iopt-cachedir-way0-set25 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 25): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100D0 iopt-cachedir-way0-set26 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 26): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100D8 iopt-cachedir-way0-set27 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 27): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100E0 iopt-cachedir-way0-set28 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 28): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100E8 iopt-cachedir-way0-set29 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 29): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100F0 iopt-cachedir-way0-set30 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 30): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5100F8 iopt-cachedir-way0-set31 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 31): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510100 iopt-cachedir-way0-set32 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 32): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510108 iopt-cachedir-way0-set33 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 33): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510110 iopt-cachedir-way0-set34 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 34): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510118 iopt-cachedir-way0-set35 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 35): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510120 iopt-cachedir-way0-set36 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 36): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510128 iopt-cachedir-way0-set37 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 37): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510130 iopt-cachedir-way0-set38 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 38): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510138 iopt-cachedir-way0-set39 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 39): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510140 iopt-cachedir-way0-set40 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 40): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510148 iopt-cachedir-way0-set41 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 41): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510150 iopt-cachedir-way0-set42 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 42): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510158 iopt-cachedir-way0-set43 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 43): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510160 iopt-cachedir-way0-set44 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 44): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510168 iopt-cachedir-way0-set45 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 45): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510170 iopt-cachedir-way0-set46 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 46): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510178 iopt-cachedir-way0-set47 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 47): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510180 iopt-cachedir-way0-set48 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 48): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510188 iopt-cachedir-way0-set49 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 49): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510190 iopt-cachedir-way0-set50 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 50): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510198 iopt-cachedir-way0-set51 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 51): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101A0 iopt-cachedir-way0-set52 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 52): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101A8 iopt-cachedir-way0-set53 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 53): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101B0 iopt-cachedir-way0-set54 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 54): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101B8 iopt-cachedir-way0-set55 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 55): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101C0 iopt-cachedir-way0-set56 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 56): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101C8 iopt-cachedir-way0-set57 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 57): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101D0 iopt-cachedir-way0-set58 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 58): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101D8 iopt-cachedir-way0-set59 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 59): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101E0 iopt-cachedir-way0-set60 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 60): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101E8 iopt-cachedir-way0-set61 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 61): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101F0 iopt-cachedir-way0-set62 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 62): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5101F8 iopt-cachedir-way0-set63 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 0, set 63): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510200 iopt-cachedir-way1-set00 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 0): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510208 iopt-cachedir-way1-set01 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 1): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510210 iopt-cachedir-way1-set02 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 2): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510218 iopt-cachedir-way1-set03 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 3): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510220 iopt-cachedir-way1-set04 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 4): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510228 iopt-cachedir-way1-set05 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 5): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510230 iopt-cachedir-way1-set06 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 6): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510238 iopt-cachedir-way1-set07 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 7): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510240 iopt-cachedir-way1-set08 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 8): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510248 iopt-cachedir-way1-set09 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 9): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510250 iopt-cachedir-way1-set10 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 10): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510258 iopt-cachedir-way1-set11 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 11): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510260 iopt-cachedir-way1-set12 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 12): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510268 iopt-cachedir-way1-set13 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 13): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510270 iopt-cachedir-way1-set14 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 14): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510278 iopt-cachedir-way1-set15 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 15): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510280 iopt-cachedir-way1-set16 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 16): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510288 iopt-cachedir-way1-set17 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 17): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510290 iopt-cachedir-way1-set18 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 18): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510298 iopt-cachedir-way1-set19 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 19): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102A0 iopt-cachedir-way1-set20 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 20): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102A8 iopt-cachedir-way1-set21 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 21): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102B0 iopt-cachedir-way1-set22 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 22): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102B8 iopt-cachedir-way1-set23 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 23): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102C0 iopt-cachedir-way1-set24 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 24): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102C8 iopt-cachedir-way1-set25 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 25): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102D0 iopt-cachedir-way1-set26 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 26): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102D8 iopt-cachedir-way1-set27 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 27): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102E0 iopt-cachedir-way1-set28 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 28): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102E8 iopt-cachedir-way1-set29 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 29): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102F0 iopt-cachedir-way1-set30 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 30): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5102F8 iopt-cachedir-way1-set31 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 31): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510300 iopt-cachedir-way1-set32 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 32): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510308 iopt-cachedir-way1-set33 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 33): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510310 iopt-cachedir-way1-set34 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 34): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510318 iopt-cachedir-way1-set35 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 35): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510320 iopt-cachedir-way1-set36 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 36): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510328 iopt-cachedir-way1-set37 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 37): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510330 iopt-cachedir-way1-set38 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 38): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510338 iopt-cachedir-way1-set39 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 39): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510340 iopt-cachedir-way1-set40 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 40): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510348 iopt-cachedir-way1-set41 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 41): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510350 iopt-cachedir-way1-set42 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 42): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510358 iopt-cachedir-way1-set43 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 43): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510360 iopt-cachedir-way1-set44 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 44): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510368 iopt-cachedir-way1-set45 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 45): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510370 iopt-cachedir-way1-set46 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 46): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510378 iopt-cachedir-way1-set47 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 47): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510380 iopt-cachedir-way1-set48 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 48): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510388 iopt-cachedir-way1-set49 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 49): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510390 iopt-cachedir-way1-set50 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 50): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510398 iopt-cachedir-way1-set51 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 51): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103A0 iopt-cachedir-way1-set52 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 52): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103A8 iopt-cachedir-way1-set53 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 53): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103B0 iopt-cachedir-way1-set54 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 54): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103B8 iopt-cachedir-way1-set55 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 55): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103C0 iopt-cachedir-way1-set56 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 56): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103C8 iopt-cachedir-way1-set57 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 57): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103D0 iopt-cachedir-way1-set58 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 58): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103D8 iopt-cachedir-way1-set59 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 59): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103E0 iopt-cachedir-way1-set60 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 60): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103E8 iopt-cachedir-way1-set61 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 61): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103F0 iopt-cachedir-way1-set62 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 62): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5103F8 iopt-cachedir-way1-set63 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 1, set 63): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510400 iopt-cachedir-way2-set00 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 0): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510408 iopt-cachedir-way2-set01 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 1): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510410 iopt-cachedir-way2-set02 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 2): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510418 iopt-cachedir-way2-set03 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 3): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510420 iopt-cachedir-way2-set04 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 4): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510428 iopt-cachedir-way2-set05 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 5): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510430 iopt-cachedir-way2-set06 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 6): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510438 iopt-cachedir-way2-set07 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 7): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510440 iopt-cachedir-way2-set08 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 8): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510448 iopt-cachedir-way2-set09 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 9): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510450 iopt-cachedir-way2-set10 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 10): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510458 iopt-cachedir-way2-set11 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 11): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510460 iopt-cachedir-way2-set12 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 12): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510468 iopt-cachedir-way2-set13 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 13): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510470 iopt-cachedir-way2-set14 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 14): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510478 iopt-cachedir-way2-set15 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 15): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510480 iopt-cachedir-way2-set16 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 16): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510488 iopt-cachedir-way2-set17 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 17): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510490 iopt-cachedir-way2-set18 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 18): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510498 iopt-cachedir-way2-set19 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 19): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104A0 iopt-cachedir-way2-set20 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 20): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104A8 iopt-cachedir-way2-set21 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 21): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104B0 iopt-cachedir-way2-set22 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 22): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104B8 iopt-cachedir-way2-set23 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 23): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104C0 iopt-cachedir-way2-set24 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 24): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104C8 iopt-cachedir-way2-set25 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 25): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104D0 iopt-cachedir-way2-set26 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 26): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104D8 iopt-cachedir-way2-set27 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 27): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104E0 iopt-cachedir-way2-set28 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 28): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104E8 iopt-cachedir-way2-set29 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 29): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104F0 iopt-cachedir-way2-set30 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 30): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5104F8 iopt-cachedir-way2-set31 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 31): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510500 iopt-cachedir-way2-set32 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 32): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510508 iopt-cachedir-way2-set33 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 33): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510510 iopt-cachedir-way2-set34 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 34): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510518 iopt-cachedir-way2-set35 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 35): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510520 iopt-cachedir-way2-set36 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 36): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510528 iopt-cachedir-way2-set37 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 37): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510530 iopt-cachedir-way2-set38 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 38): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510538 iopt-cachedir-way2-set39 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 39): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510540 iopt-cachedir-way2-set40 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 40): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510548 iopt-cachedir-way2-set41 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 41): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510550 iopt-cachedir-way2-set42 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 42): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510558 iopt-cachedir-way2-set43 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 43): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510560 iopt-cachedir-way2-set44 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 44): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510568 iopt-cachedir-way2-set45 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 45): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510570 iopt-cachedir-way2-set46 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 46): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510578 iopt-cachedir-way2-set47 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 47): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510580 iopt-cachedir-way2-set48 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 48): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510588 iopt-cachedir-way2-set49 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 49): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510590 iopt-cachedir-way2-set50 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 50): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510598 iopt-cachedir-way2-set51 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 51): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105A0 iopt-cachedir-way2-set52 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 52): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105A8 iopt-cachedir-way2-set53 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 53): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105B0 iopt-cachedir-way2-set54 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 54): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105B8 iopt-cachedir-way2-set55 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 55): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105C0 iopt-cachedir-way2-set56 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 56): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105C8 iopt-cachedir-way2-set57 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 57): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105D0 iopt-cachedir-way2-set58 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 58): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105D8 iopt-cachedir-way2-set59 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 59): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105E0 iopt-cachedir-way2-set60 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 60): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105E8 iopt-cachedir-way2-set61 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 61): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105F0 iopt-cachedir-way2-set62 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 62): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5105F8 iopt-cachedir-way2-set63 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 2, set 63): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510600 iopt-cachedir-way3-set00 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 0): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510608 iopt-cachedir-way3-set01 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 1): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510610 iopt-cachedir-way3-set02 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 2): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510618 iopt-cachedir-way3-set03 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 3): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510620 iopt-cachedir-way3-set04 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 4): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510628 iopt-cachedir-way3-set05 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 5): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510630 iopt-cachedir-way3-set06 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 6): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510638 iopt-cachedir-way3-set07 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 7): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510640 iopt-cachedir-way3-set08 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 8): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510648 iopt-cachedir-way3-set09 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 9): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510650 iopt-cachedir-way3-set10 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 10): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510658 iopt-cachedir-way3-set11 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 11): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510660 iopt-cachedir-way3-set12 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 12): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510668 iopt-cachedir-way3-set13 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 13): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510670 iopt-cachedir-way3-set14 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 14): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510678 iopt-cachedir-way3-set15 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 15): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510680 iopt-cachedir-way3-set16 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 16): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510688 iopt-cachedir-way3-set17 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 17): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510690 iopt-cachedir-way3-set18 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 18): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510698 iopt-cachedir-way3-set19 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 19): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106A0 iopt-cachedir-way3-set20 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 20): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106A8 iopt-cachedir-way3-set21 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 21): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106B0 iopt-cachedir-way3-set22 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 22): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106B8 iopt-cachedir-way3-set23 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 23): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106C0 iopt-cachedir-way3-set24 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 24): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106C8 iopt-cachedir-way3-set25 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 25): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106D0 iopt-cachedir-way3-set26 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 26): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106D8 iopt-cachedir-way3-set27 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 27): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106E0 iopt-cachedir-way3-set28 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 28): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106E8 iopt-cachedir-way3-set29 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 29): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106F0 iopt-cachedir-way3-set30 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 30): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5106F8 iopt-cachedir-way3-set31 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 31): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510700 iopt-cachedir-way3-set32 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 32): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510708 iopt-cachedir-way3-set33 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 33): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510710 iopt-cachedir-way3-set34 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 34): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510718 iopt-cachedir-way3-set35 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 35): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510720 iopt-cachedir-way3-set36 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 36): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510728 iopt-cachedir-way3-set37 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 37): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510730 iopt-cachedir-way3-set38 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 38): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510738 iopt-cachedir-way3-set39 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 39): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510740 iopt-cachedir-way3-set40 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 40): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510748 iopt-cachedir-way3-set41 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 41): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510750 iopt-cachedir-way3-set42 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 42): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510758 iopt-cachedir-way3-set43 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 43): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510760 iopt-cachedir-way3-set44 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 44): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510768 iopt-cachedir-way3-set45 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 45): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510770 iopt-cachedir-way3-set46 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 46): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510778 iopt-cachedir-way3-set47 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 47): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510780 iopt-cachedir-way3-set48 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 48): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510788 iopt-cachedir-way3-set49 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 49): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510790 iopt-cachedir-way3-set50 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 50): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x510798 iopt-cachedir-way3-set51 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 51): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107A0 iopt-cachedir-way3-set52 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 52): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107A8 iopt-cachedir-way3-set53 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 53): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107B0 iopt-cachedir-way3-set54 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 54): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107B8 iopt-cachedir-way3-set55 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 55): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107C0 iopt-cachedir-way3-set56 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 56): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107C8 iopt-cachedir-way3-set57 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 57): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107D0 iopt-cachedir-way3-set58 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 58): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107D8 iopt-cachedir-way3-set59 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 59): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107E0 iopt-cachedir-way3-set60 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 60): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107E8 iopt-cachedir-way3-set61 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 61): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107F0 iopt-cachedir-way3-set62 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 62): V 30, Tag 31:63; reserved 0:29
  ;; BEHAVIOUR: A read loads IOC_IOPT_Cache from this IOPT cache entry; a write stores IOC_IOPT_Cache into it ([CBEREG] 5.1).
  (#x5107F8 iopt-cachedir-way3-set63 8 #x0000000000000000 :rw #x00000003FFFFFFFF) ; [CBEREG] 5.1 IOC_IOPT_CacheDir (way 3, set 63): V 30, Tag 31:63; reserved 0:29
  (#x510800 iost-cache-entry00 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 0): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510808 iost-cache-entry01 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 1): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510810 iost-cache-entry02 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 2): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510818 iost-cache-entry03 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 3): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510820 iost-cache-entry04 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 4): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510828 iost-cache-entry05 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 5): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510830 iost-cache-entry06 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 6): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510838 iost-cache-entry07 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 7): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510840 iost-cache-entry08 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 8): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510848 iost-cache-entry09 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 9): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510850 iost-cache-entry10 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 10): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510858 iost-cache-entry11 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 11): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510860 iost-cache-entry12 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 12): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510868 iost-cache-entry13 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 13): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510870 iost-cache-entry14 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 14): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510878 iost-cache-entry15 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 15): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510880 iost-cache-entry16 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 16): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510888 iost-cache-entry17 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 17): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510890 iost-cache-entry18 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 18): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x510898 iost-cache-entry19 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 19): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108A0 iost-cache-entry20 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 20): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108A8 iost-cache-entry21 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 21): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108B0 iost-cache-entry22 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 22): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108B8 iost-cache-entry23 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 23): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108C0 iost-cache-entry24 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 24): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108C8 iost-cache-entry25 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 25): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108D0 iost-cache-entry26 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 26): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108D8 iost-cache-entry27 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 27): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108E0 iost-cache-entry28 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 28): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108E8 iost-cache-entry29 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 29): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108F0 iost-cache-entry30 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 30): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  (#x5108F8 iost-cache-entry31 8 #x0000000000000000 :rw #xB00003FFFFFFFFE7) ; [CBEREG] 5.2 IOC_IOST_Cache (entry 31): V 0, Tag 2:3, IOPT_Base_RPN 22:51, NPPT 52:58, PS 61:63; reserved 1, 4:21, 59:60
  ;; BEHAVIOUR: A write starts the invalidate of IO_Segment_ID in the IOST cache. B reads 1 while the operation is in progress and 0 when it is complete ([CBEREG] 5.3).
  ;; PS3: B outside the mask: no IOC cache is described, so the invalidate is done at once
  (#x510900 ioc-iost-cacheinvd 8 #x0000000000000000 :rw #x00000007F0000000) ; [CBEREG] 5.3 IOC_IOST_CacheInvd: IO_Segment_ID 29:35, B 63; reserved 0:28, 36:62
  ;; BEHAVIOUR: A write invalidates the IOPT cache entries from IOPTE_DRA to IOPTE_DRA + NE. B reads 1 while the operation is in progress and 0 when it is complete ([CBEREG] 5.4).
  ;; PS3: B outside the mask: no IOC cache is described, so the invalidate is done at once
  (#x510908 ioc-iopt-cacheinvd 8 #x0000000000000000 :rw #xFFE003FFFFFFFFF8) ; [CBEREG] 5.4 IOC_IOPT_CacheInvd: NE 0:10, IOPTE_DRA 22:60, B 63; reserved 11:21, 61:62
  (#x510910 ioc-iopt-cache 8 #x0000000000000000 :rw #xF80003FFFFFFFFFF) ; [CBEREG] 5.5 IOC_IOPT_Cache: PP 0:1, M 2, SO 3:4, RPN 22:51, H 52, IOID 53:63; reserved 5:21
  ;; BEHAVIOUR: When E is 0 the I/O translation unit is disabled and this is the only IOC address translation MMIO register that can be accessed. E must equal IOC_IOCmd_Cfg[TE] ([CBEREG] 5.6).
  (#x510918 ioc-iost-origin 8 #x0000000000000000 :rw #x800003FFFFFFFC00) ; [CBEREG] 5.6 IOC_IOST_Origin: E 0, IOST_Origin 22:51, HW 52, HL 53; reserved 1:21, 54:63
  ;; BEHAVIOUR: On an I/O exception the capture sets V to 1. Information is captured only while V is 0. Software sets V to 0 after it handles the exception ([CBEREG] 5.7).
  (#x510920 ioc-io-excpstat 8 #x0000000000000000 :rw #xE0000007FFFFFFFF) ; [CBEREG] 5.7 IOC_IO_ExcpStat: V 0, SPF 1:2, Address 29:51, RW 52, IOID 53:63; reserved 3:28
  (#x510928 ioc-io-excpmask 8 #x0000000000000000 :rw #x6000000000000000) ; [CBEREG] 5.8 IOC_IO_ExcpMask: SFE 1 (segment fault), PFE 2 (page fault); reserved 0, 3:63
  ;; BEHAVIOUR: A non-zero Debug_Control halts the I/O translation (Xlate) hardware on the listed condition. P set to 1 disables all latches in the Xlate hardware until HARD_RESET# ([CBEREG] 5.9).
  (#x510930 ioc-xlatecfg 8 #x0000000000000000 :rw #xFF80000000000000) ; [CBEREG] 5.9 IOC_XlateCfg: Retry_Prescaler 0:3, Debug_Control 4:7, P 8; reserved 9:63
  ;; BED at BE_MMIO_Base + x'513600' ([CBEREG] Table 9-1)
  ;; BEHAVIOUR: TFIFO set enables the transmit FIFO after bit levelization; clearing it resets the transmit FIFO. BTraining set starts training transmission; clearing it stops it ([CBEREG] 9.1).
  (#x513600 bed-lnk0-transbyttrngcntl 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] 9.1 BED_Lnk0_TransBytTrngCntl: TFIFO 0, BTraining 1, Rsvd_I 2:3, BED_Trace_Control 4:5 (Lnk0 only), TL 6:7; reserved 8:63. Typical value after training x'8200000'.
  ;; BEHAVIOUR: TFIFO set enables the transmit FIFO after bit levelization; clearing it resets the transmit FIFO. BTraining set starts training transmission; clearing it stops it ([CBEREG] 9.1).
  (#x513608 bed-lnk1-transbyttrngcntl 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] 9.1 BED_Lnk1_TransBytTrngCntl: TFIFO 0, BTraining 1, Rsvd_I 2:3, TL 6:7; bits 4:5 are reserved here but are latch bits, so they are kept; reserved 8:63. Typical value after training x'8200000'.
  ;; BEHAVIOUR: BTraining starts the hardware hunt for the training pattern and must be reset after training. BSLC, Byt_Lev_Comp and Alignment_Failed are set by hardware. Software modifies Alignment_Failed only while training is not active ([CBEREG] 9.2).
  (#x513610 bed-recbyttrngcntl-lnk0 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] 9.2 BED_RecBytTrngCntl_Lnk0: BTraining 0, BSLC 1, Byt_Lev_Comp 2, Alignment_Failed 3, PData_Untrained 4, Data_Skip_Count 5:7; reserved 8:63
  ;; BEHAVIOUR: BTraining starts the hardware hunt for the training pattern and must be reset after training. BSLC, Byt_Lev_Comp and Alignment_Failed are set by hardware. Software modifies Alignment_Failed only while training is not active ([CBEREG] 9.2).
  (#x513618 bed-recbyttrngcntl-lnk1 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] 9.2 BED_RecBytTrngCntl_Lnk1: BTraining 0, BSLC 1, Byt_Lev_Comp 2, Alignment_Failed 3, PData_Untrained 4, Data_Skip_Count 5:7; reserved 8:63
  ;; BEHAVIOUR: RRAC_Reg_Reset is set by hardware during a FlexIO register reset and cleared when the sequence completes; software can set it to start a reset. RRAC_Reg_Cmd_Err is set by hardware when a write arrives while a FlexIO register command is in progress ([CBEREG] 9.3).
  (#x513620 bed-rrac-regcntl 8 #x0000000000000000 :rw #xEFFFFFFF00000000) ; [CBEREG] 9.3 BED_RRAC_RegCntl: RRAC_Reg_Reset 0, RRAC_Reg_Cmd 1, RRAC_Reg_Cmd_Err 2, Rsvd_I 3 (unpredictable, left out), RRAC_Reg_Add_RW 4:15, RRAC_Reg_Wrt_Data 16:31; reserved 32:63
  ;; BEHAVIOUR: A read issues the FlexIO read at the address in BED_RRAC_RegCntl and returns the value when the read sequence is complete ([CBEREG] 9.4).
  (#x513628 bed-rrac-regrddat 8 #x0000000000000000 :rw #xFFFF000000000000) ; [CBEREG] 9.4 BED_RRAC_RegRdDat: RRAC_Reg_Rd_Data 0:15; reserved 16:63
  ;; EIB at BE_MMIO_Base + x'511800' ([CBEREG] Table 10-1)
  ;; BEHAVIOUR: LLD_Mask 0 sends an interrupt to IIC_IS[59] when EIB_Int[LLD_Ind] is set. LLD_Mask 1 masks that interrupt ([CBEREG] 10.1).
  (#x511800 eib-ac0-ctl 8 #x8806000000000000 :rw #xFFFF800000000000) ; [CBEREG] 10.1 EIB_AC0_CTL: CRR 0, SSM 1, PAAM_WC 2:3, AC0_WBFD 4:5, WBFO 6, WBPF 7, WBStall 8, WBSO 9, LLDW 10:11, Arb_LFSR 12, LLA_OpMode 13:15, LLD_Mask 16; reserved 17:63. Reset x'88060000_00000000'.
  ;; BEHAVIOUR: An MMIO write that sets LLD_Ind from 0 to 1 causes IIC_IS[59] to be set, if EIB_AC0_CTL[16] is 0. Only a 0-to-1 transition sends an interrupt, and LLD_Ind does not send another until it is reset to 0. Spare bits have no side effects ([CBEREG] 10.2).
  (#x511810 eib-int 8 #x0000000000000000 :rw #xF000000000000000) ; [CBEREG] 10.2 EIB_Int: LLD_Ind 0, Spare 1:3; reserved 4:63
  (#x511840 eib-lbar0 8 #x0000000000000000 :rw #xFFFFFC0000000000) ; [CBEREG] 10.3 EIB_LBAR0: LBAR0 0:21; reserved 22:63 *(a gap: [CBEREG] gives no value)*
  (#x511848 eib-lbamr0 8 #x0000000000000000 :rw #xFFFFFC0000000000) ; [CBEREG] 10.4 EIB_LBAMR0: LBAMR0 0:21; reserved 22:63 *(a gap: [CBEREG] gives no value)*
  (#x511850 eib-lbar1 8 #x0000000000000000 :rw #xFFFFFC0000000000) ; [CBEREG] 10.4.1 EIB_LBAR1: LBAR1 0:21; reserved 22:63
  (#x511858 eib-lbamr1 8 #x0000000000000000 :rw #xFFFFFC0000000000) ; [CBEREG] 10.4.2 EIB_LBAMR1: LBAMR1 0:21; reserved 22:63
  (#x511870 eib-cfg 8 #x0008000000000000 :rw #xFFFFFF0000000000) ; [CBEREG] 10.4.3 EIB_Cfg: S0 0, S1 1, S2 2, S3 3, D0 4, D1 5, D2 6, D3 7, MP 8, DBT 9:10, NCRS0 11, NCRS1 12, CSw13..CSw23 13:23; reserved 24:63. Reset x'00080000_00000000'.
  ;; BIC 0 BClk at BE_MMIO_Base + x'512200' ([CBEREG] Table A-4)
  ;; BEHAVIOUR: Env_Recept_En 0: envelope receive logic is disabled until it is 1; BED data and valid are ignored until then. Transport_Trans_En 0: no envelopes are formed; 1 forms them and passes them to the link-send logic ([CBEREG] A.10.1).
  (#x512200 if0init 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] A.10.1 IF0INIT: Env_Recept_En 0, Transport_Trans_En 1, Rsvd_I 2:7; reserved 8:63
  ;; BIC 1 BClk at BE_MMIO_Base + x'513200' ([CBEREG] Table A-4)
  ;; BEHAVIOUR: Env_Recept_En 0: envelope receive logic is disabled until it is 1; BED data and valid are ignored until then. Transport_Trans_En 0: no envelopes are formed; 1 forms them and passes them to the link-send logic ([CBEREG] A.10.1).
  (#x513200 if1init 8 #x0000000000000000 :rw #xFF00000000000000) ; [CBEREG] A.10.1 IF1INIT: Env_Recept_En 0, Transport_Trans_En 1, Rsvd_I 2:7; reserved 8:63

  ;; ---- the IOC's fault isolation registers in the IIC's area ([CBEREG] Table 6-1, A.11: their fields are not in
  ;; [CBEREG]; each is 64 bits R/W, reset 0 *(a gap: [CBEREG] gives no value)*, and keeps every bit)
  (#x508500 ioc-fir-reset 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF)
  (#x508508 ioc-fir-set 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF)
  (#x508510 ioc-fir-chkstpenbl 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF)
  (#x508518 ioc-fir-errmask 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF)
  (#x508520 ioc-fir-syserrenbl 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF)
  (#x508528 ioc-fir 8 #x0000000000000000 :rw #xFFFFFFFFFFFFFFFF))
