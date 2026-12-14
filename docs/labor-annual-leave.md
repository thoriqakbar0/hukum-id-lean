# Historical annual leave: ordinary employment in 2019

[UU 13/2003 Pasal 79(2)(c), PDF p. 32](https://peraturan.bpk.go.id/Download/31128/UU%20Nomor%2013%20Tahun%202003.pdf#page=32)
sets a floor of 12 working days after 12 uninterrupted months of service.
For ordinary employment in the 2019 model, 12 months reaches the floor; 11
does not. An employer could offer more generous contractual terms: below
the threshold is not a finding of zero leave. The specific terms for
taking leave are addressed by Pasal 79(3), not computed here.

[Pasal 84, PDF p. 33](https://peraturan.bpk.go.id/Download/31128/UU%20Nomor%2013%20Tahun%202003.pdf#page=33)
provides full wage when the statutory right is used. The CLI requires a
separate attestation of actual statutory annual leave use before applying
that rule; completing 12 months is not itself evidence of leave having been
taken. Full wage here is a treatment, not a payroll calculation.

```sh
lake exe annualleave 2019 ordinary-employee 11 floor-only          # below this statutory threshold
lake exe annualleave 2019 ordinary-employee 12 floor-only          # 12 working days
lake exe annualleave 2019 ordinary-employee 12 taken-under-right   # 12 days; full-wage treatment
lake exe annualleave 2019 ordinary-employee 12 unverified-use       # 12 days; wage treatment unknown
```

**Version and scope.** [Pasal 193, PDF p. 79](https://peraturan.bpk.go.id/Download/31128/UU%20Nomor%2013%20Tahun%202003.pdf#page=79)
sets commencement on promulgation; [JDIH BPK](https://peraturan.bpk.go.id/Details/43013/uu-no-13-tahun-2003)
records 25 March 2003 and statutory amendments from 2020 onward. The
[official PDF pin](../corpus/labor/annual-leave-2003.json) is the original
enactment. This model evaluates **2019 only**, with verified Indonesian
ordinary employment outside special long-rest cases under Pasal 79(2)(d)
and (4)–(5). It does not determine worker status, whether a break
interrupts service, exact accrual dates, how much leave remains, when it can
be taken, contractual enhancements, long rest, or current rules.

**Verification.** A successful model trace proves at least 12 completed
uninterrupted months and fixes the statutory minimum at 12 working days.
The wage proof prevents claiming full wage without the verified-use input.
Tests check 11/12/13 months, unknown service and use, and missing,
overlapping and incorrect source records. Independent legal review has not
been recorded.
