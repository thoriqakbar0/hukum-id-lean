# KUP filing dates for a 2022 entity return

An Indonesian entity with a full tax year ending **31 December 2022** had an ordinary annual income-tax return deadline of **Sunday, 30 April 2023**. DJP reported the cutoff as 24:00 WIB that day. For a verified first extension notice received by that cutoff, the model returns the date stated in the notice, up to **30 June 2023**. [DJP press release SP-17/2023, page 1](https://pajak.go.id/id/siaran-pers/kinerja-penyampaian-spt-tahunan-badan-30-april-2023)

```sh
lake exe kup3date 2022-12-31 none
lake exe kup3date 2022-12-31 verified 2023-04-30 2023-05-15
lake exe kup3date 2022-12-31 verified 2023-04-30 2023-06-30
```

These cases return 30 April, 15 May, and 30 June respectively. The two dates after `verified` are the effective receipt date in WIB and the last filing date stated in the notice. Supply the date established by the applicable receipt or dispatch evidence. The `none` argument affirms that no extension was claimed. Omitting the notice or supplying `unverified` leaves the result unknown.

## Translating the sources

| Operand or condition | Historical evidence and interpretation |
| --- | --- |
| Four calendar months from year-end | KUP Pasal 3(3)(c) sets the entity baseline. Adding four months to 31 December lands on the last valid day of April. The same wording appears in the 2023 Ministry of Finance consolidation. [UU 28/2007, Pasal I angka 4, PDF p. 11](https://www.peraturan.go.id/files/uu28-2007.pdf#page=11) · [SDSN Pajak, PDF pp. 18–19](https://jdih.kemenkeu.go.id/api/download/50e4f976-7d46-4bbc-9230-e213a1674197/SDSN%20Pajak.pdf#page=18) |
| Sunday cutoff | PMK 243 Pasal 9(2) governs the annual entity return. Its Pasal 12 next-working-day provision refers to the reports in Pasal 10 and 11. DJP's dated press release confirms the annual cutoff on Sunday. [PMK 243/PMK.03/2014](https://jdih.kemenkeu.go.id/api/download/fulltext/2014/243~PMK.03~2014Per.htm) · [DJP press release](https://pajak.go.id/id/siaran-pers/kinerja-penyampaian-spt-tahunan-badan-30-april-2023) |
| Receipt date | PER-21 Pasal 4(1) and PMK 243 Pasal 14(1) require submission before the filing period expires. PER-21 Pasal 5 identifies evidence for different submission channels. A receipt dated 30 April WIB falls on the last day. A receipt dated 1 May misses it. [PER-21/PJ/2009, Pasal 4–5](https://jdih.kemenkeu.go.id/api/download/fulltext/2009/21~PJ~2009Per.htm) |
| Through-date and cap | PMK 243 Pasal 16A(1), inserted in 2018, uses the period stated in the notice. KUP Pasal 3(4), PMK 243 Pasal 13(1), and PER-21 Pasal 2(2) limit the extension to two months from the ordinary deadline. A notice ending on 15 May uses 15 May, even though the ceiling is 30 June. [PMK 9/PMK.03/2018, Pasal I angka 8, PDF p. 14](https://jdih.kemenkeu.go.id/api/download/fulltext/2018/9~PMK.03~2018Per.pdf#page=14) |

PER-21 took effect on 2 March 2009 under Pasal 11. PMK 243 took effect on 24 December 2014 under Pasal 27. The 2018 insertion took effect on promulgation, 26 January 2018, under Pasal II. The 2018 amendment also revised the reports under Pasal 10 and 11. PMK 18/2021 Pasal 104 amended definitions and SPT corrections in PMK 243 Pasal 1 and 20. The annual deadline, notice cutoff, and stated-period rules above therefore use the 2014 provisions together with the 2018 insertion. The 2023 consolidation cross-checks the statute through UU 6/2023. [PMK 9/2018, PDF pp. 10–14](https://jdih.kemenkeu.go.id/api/download/fulltext/2018/9~PMK.03~2018Per.pdf#page=10) · [PMK 18/2021, PDF pp. 99–102](https://jdih.kemenkeu.go.id/api/download/39fdb2fc-1736-4ebb-80f5-d257f75df0b5/18~PMK.03~2021Per.pdf#page=99)

## Facts supplied by the caller

`verified` means the caller has established that the notice belongs to this entity and return, and has checked its delivery evidence, contents, supporting documents, signature and authority. Those requirements appear in KUP Pasal 3(5), PMK 243 Pasal 14–16 and PER-21 Pasal 4–6. The model checks the supplied dates. A notice outside the supported interval yields an abstention. Repeat notices, deemed acceptance, special relief, filing obligations, payment deadlines, and sanctions require separate evidence. Dates for other year-ends and taxpayer classes are outside this historical fixture. Independent legal review is outstanding.

## Source pins

SHA-256 of the files checked on 9 December 2026. For the DJP release the digest covers the PDF attachment on the linked release page.

| File | SHA-256 |
| --- | --- |
| UU 28/2007 PDF | `2cca78d98d67a5449819ee4720de3eb1148530f0ef0717062aa88b5aed3a732f` |
| PER-21/PJ/2009 JDIH HTML | `9d7477d07747003c58a2a744bf02387ba3aeeabc1b3b8d248f99fa7c472b1f88` |
| PMK 243/2014 JDIH HTML | `82fa4d1cec465d6e33729cc46ac47f5dbf695f68c3c88a5d8bb77d4b83d06e8b` |
| PMK 9/2018 PDF | `00a8982e00c14c41dae169774e00f9f96236491615cd452a651e095e9e5cf14a` |
| PMK 18/2021 PDF | `ed2892a5f93244aa4678a0f3756e40d8fea18cf6dc491354fa56756b4941b454` |
| SDSN Pajak 2023 PDF | `45716e25368d0218b53857841a22decd123897902e6fe24b71a25b17f4336dfc` |
| DJP SP-17/2023 PDF | `a9dc6ba6ce3182cf3d31f83513a225188e7504918a533212cd53d0a6933517bf` |
