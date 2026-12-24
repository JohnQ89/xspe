/* SPDX-License-Identifier: GPL-3.0-or-later */
/* The bitcode side of xcc_aotlib (aotlib.cmake): an image without an entry, which the host enters through
 * the thunks of its functions, as a kit's C is: the resolute's main calls kit_main. It calls host functions
 * of each class, one that calls its functions back from within, reads and writes a host object, keeps a
 * thread-local count, and has a second host thread run on a state of its own; host threads at once count
 * on its atomics, which must lose no step. Its objects are the host's by name too (as a kit's state table
 * is its resolute's): each side reads what the other wrote. It gives the host its functions' addresses,
 * which the host calls (as a kit hands its recompiler the steps its blocks call): a static one, one from a
 * table in the data, one of floating arguments, one the host keeps and calls from a thread of its own and
 * gives back, one whose loop goes back to a division (the interpreter's step), and the last function of the
 * code, an empty one; two pointers to one function are equal on both sides. Those calls go by the ways in after
 * the image (tools/cbcaot/ways.h), which aot_far puts past the 128 MiB that an AArch64 b reaches.
 * Built with AOT_NO_WAY it gives one of seven integer arguments, which the host's call must refuse by name. */
extern int host_counter;
int host_twice(int x);
double host_scale(double x, float f);
int host_call_back(int x);
void host_say(const char *s, long v);
void host_threads(void);
void host_race(void);
long host_shared(void);
long host_apply(long (*f)(long), long x);
double host_apply_fp(double (*f)(double, float), double a, float b);
void host_keep(long (*f)(long));
long (*host_kept(void))(long);
long host_kept_in_thread(long x);
long host_apply7(long (*f)(long, long, long, long, long, long, long));
unsigned long host_apply_div(unsigned long (*f)(unsigned long, unsigned long), unsigned long n, unsigned long d);
long host_same(long (*f)(long), long (*g)(long));
long host_call_void(void (*f)(void));

/* read and written by the host by name */
int aot_shared[4] = {1, 2, 3, 4};
long aot_zeroed;
long aot_added(void);
long aot_swapped(void);
unsigned aot_bits(void);

static __thread int tls_count = 5;
static volatile char aot_far[160 << 20];

/* nothing reaches it: not lowered, so the host thread-local it names need not exist */
static int
unreached(void)
{
	extern __thread int host_tls;

	return host_tls;
}

int aot_square(int x) { return x * x; }
double aot_mix(double a, float b, int c) { return a * b + c; }
unsigned char aot_byte(unsigned v) { return (unsigned char)(v + 1); }
int aot_tls_bump(void) { return ++tls_count; }

static long added, swapped;
static unsigned bits;
static int ctor_ran;

__attribute__((constructor)) static void
aot_ctor_init(void)
{
	ctor_ran = 42;
}

/* N steps of each atomic, from host threads at once: fetch_add, a compare-and-swap loop, fetch_or */
void
aot_count(int n, int bit)
{
	int i;

	for (i = 0; i < n; i++) {
		long old = __atomic_load_n(&swapped, __ATOMIC_ACQUIRE);

		__atomic_fetch_add(&added, 1, __ATOMIC_SEQ_CST);
		while (!__atomic_compare_exchange_n(&swapped, &old, old + 1, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST))
			;
	}
	__atomic_fetch_or(&bits, 1u << bit, __ATOMIC_SEQ_CST);
}

/* given to the host by their addresses */
static long aot_triple(long x) { return 3 * x + aot_square(2); }
static long aot_negate(long x) { return -x; }
static double aot_hyp(double a, float b) { return a * a + b * b; }
long aot_sum7(long a, long b, long c, long d, long e, long f, long g) { return a + b + c + d + e + f + g; }

static long (*const aot_table[2])(long) = {aot_negate, aot_triple};

/* its loop goes back to a division, which no block plans (the interpreter's step) */
static unsigned long
aot_div_loop(unsigned long n, unsigned long d)
{
	do
		n /= d;
	while (n > d);
	return n;
}

static __attribute__((noinline)) long
aot_place(void)
{
	volatile char here = 0;

	return (long)&here;
}

/* the host calls it back from within itself, N deep: a callback's frames go below those of the function that called
 * the host, whose words stay as they were, and the stack comes back to where it was; the wrong ones counted */
static long
aot_under(long n)
{
	volatile long t[32];
	long k, at = aot_place(), bad = 0;

	for (k = 0; k < 32; k++)
		t[k] = n * 100 + k;
	if (n > 0)
		bad = host_apply(aot_under, n - 1) - 1;
	for (k = 0; k < 32; k++)
		bad += t[k] != n * 100 + k;
	return bad + (aot_place() != at);
}

static void aot_last(void);

long aot_added(void) { return added; }
long aot_swapped(void) { return swapped; }
unsigned aot_bits(void) { return bits; }

void
kit_main(void)
{
	aot_far[sizeof aot_far - 1] = 1;
	if (ctor_ran != 42)
		host_say("ctor-missing", ctor_ran);
	host_say("twice", host_twice(21));
	host_say("scale x1000", (long)(host_scale(1.5, 2.0f) * 1000));
	host_say("callback", host_call_back(7));
	host_counter += 3;
	host_say("counter", host_counter);
	host_say("tls", aot_tls_bump());
	host_threads();
	host_say("tls again", aot_tls_bump());
	host_race();
	host_say("added", aot_added());
	host_say("swapped", aot_swapped());
	host_say("bits", (long)aot_bits());
	aot_shared[3] = 40;
	host_say("host's sum", host_shared());
	host_say("host's writes", aot_shared[0] + aot_zeroed);
	host_say("pointer", host_apply(aot_triple, 14));
	host_say("pointer from the data", host_apply(aot_table[0], 9));
	host_say("pointer x1000", (long)(host_apply_fp(aot_hyp, 1.5, 2.0f) * 1000));
	host_keep(aot_triple);
	host_say("pointer kept is ours", host_kept() == aot_triple);
	host_say("pointer in a thread", host_kept_in_thread(5));
	host_say("pointer back, called here", host_kept()(3));
	host_say("two pointers equal here", aot_table[1] == aot_triple);
	host_say("two pointers equal there", host_same(aot_table[1], aot_triple));
	host_say("pointer to a loop", (long)host_apply_div(aot_div_loop, 100, 3));
	host_say("wrong words over callbacks", aot_under(30));
	host_say("pointer to one word", host_call_void(aot_last));
#ifdef AOT_NO_WAY
	host_say("pointer of seven", host_apply7(aot_sum7));
#endif
}

/* the shortest function xcc makes (its frame and its return: five words), the last of the code */
static void aot_last(void) {}
