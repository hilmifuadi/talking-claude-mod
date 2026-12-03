<p align="center">
  <img src="assets/banner.png" alt="Claude, out loud. Jawaban Claude dibacain pakai suara pilihan kamu." width="100%">
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Bahasa Indonesia</b>
</p>

# talking-claude-mod

pernah ga, nungguin Claude Code kerja sambil melototin layar, padahal pengen ditinggal bikin kopi?

nah mod ini bikin jawaban Claude dibacain pakai suara dari [Fish Audio](https://fish.audio). jadi mata lu bisa ke mana aja, kuping tetep dapet kabar

```
/talk                      ngomong pakai suara default
/talk spongebob, cheerful  cari suara dari namanya, sekalian kasih mood
/talk off                  diem
```

jalan di Windows. **Mac sama Linux baru ditambahin dan belum dites di mesin beneran**, jadi kalau nyoba terus error, [kabarin di sini](https://github.com/hilmifuadi/talking-claude-mod/issues). Yg Windows dites di Claude Code 2.1 versi desktop app.

## Cara pasang

**1. Pasang mod-nya.** Di Claude Code versi terminal, ketik:

```
/plugin install talking-claude-mod --marketplace hilmifuadi/talking-claude-mod
```

atau clone langsung ke folder skills (ini yg kepake juga di desktop app):

```powershell
git clone https://github.com/hilmifuadi/talking-claude-mod "$HOME\.claude\skills\talking-claude-mod"
```

kalau di Mac atau Linux:

```bash
git clone https://github.com/hilmifuadi/talking-claude-mod ~/.claude/skills/talking-claude-mod
```

**2. Ambil API key Fish Audio.**

1. [Daftar atau login](https://fish.audio/app/developers/get-started/) di Fish Audio. Buat mulai ga perlu kartu kredit.
2. Di halaman developer, bikin API key baru.
3. Langsung copy, terus simpen sendiri. jangan dibagi-bagi

abis itu jalanin ini di PowerShell lu sendiri, `key-kamu` diganti key yg tadi. Key-nya jangan di-paste ke chat ya. baru pertama pakai PowerShell? intip [FAQ](#faq)

```powershell
[Environment]::SetEnvironmentVariable('FISH_API_KEY', 'key-kamu', 'User')
```

**Di Mac atau Linux** ga pakai PowerShell. key-nya disimpen di file setting:

```bash
mkdir -p ~/.config/talk
cat > ~/.config/talk/env <<'END'
FISH_API_KEY='key-kamu'
# optional presets
TALK_VOICES='id-default,id-preset-1,id-preset-2'
END
chmod 600 ~/.config/talk/env
```

Mac muter suaranya pakai `afplay`. di Linux pasang dulu `mpv`, `ffmpeg`, atau `mpg123`. Dua-duanya butuh `bash` sama `curl`

**3. Reload** pakai `/reload-plugins` atau buka sesi baru, terus ketik `/talk`. udah gitu doang

## Perintahnya

| Ketik | Hasilnya |
| --- | --- |
| `/talk` | Suara nyala, suara default, tanpa gaya |
| `/talk 1` | Preset 1 (bisa sampai 9) |
| `/talk spongebob` | Suara paling sering dipakai yg namanya cocok |
| `/talk <ID 32 karakter>` | Persis suara itu |
| `/talk , pelan dan kalem` | Suara default pakai gaya |
| `/talk 2, semangat` | Preset 2 pakai gaya |
| `/talk off` | Suara mati |

komanya penting. yg di depan koma itu suaranya, yg di belakang itu gayanya. pilihan terakhir diinget, dan seberapa kerasa gayanya tergantung suara yg dipakai

## Bikin preset sendiri

pilih suara di [fish.audio](https://fish.audio), copy ID-nya, jejerin pakai koma. yg pertama jadi default, sisanya jadi `/talk 1`, `/talk 2`, dst

```powershell
[Environment]::SetEnvironmentVariable('TALK_VOICES', 'id-default,id-preset-1,id-preset-2', 'User')
```

di Mac dan Linux, `TALK_VOICES` diisi di `~/.config/talk/env`

kalau ga diisi, `/talk` pakai suara bawaan Fish Audio

## Kalau jawabannya panjang

tenang, lu ga bakal disuruh dengerin kode dibacain satu-satu

- Selama suara nyala, Claude diminta buka jawaban panjang pakai ringkasan dulu, terus ada baris `Detailnya di bawah:`. Yg dibacain cuma ringkasannya.
- Blok kode, tabel, sama link ga pernah dibacain.
- Mentok di 600 karakter, berhentinya di akhir kalimat.

aturan ringkasan ini sifatnya instruksi ke model, jadi sesekali bisa meleset

## Privasi dan biaya

yg ini baca dulu sebelum dinyalain

- **Teks jawaban yg dibacain itu dikirim ke Fish Audio.** [Terms mereka](https://fish.audio/terms/) bolehin konten dan data pemakaian dipakai buat ningkatin model. Jadi matiin kalau lagi ngerjain yg rahasia. Defaultnya mati sampai lu nyalain sendiri.
- Model defaultnya `s3-pro-free`, [tertulis $0](https://docs.fish.audio/developer-guide/models-pricing/pricing-and-rate-limits) per Desember 2026, pakai batas fair use yg angkanya ga dipublish. Harga bisa berubah, jadi cek dashboard sesekali.
- Mau model lain, set `FISH_MODEL`. Yg berbayar motong saldo API.
- Banyak suara komunitas yg niruin orang asli. Pakai yg bijak, jangan sampai orang ngira itu beneran omongan orangnya.

## Kekurangannya

- Suara di Mac dan Linux belum pernah dites di mesin beneran.
- Di Windows ada jeda sebentar sebelum ngomong, buat bangunin speaker biar kata pertamanya ga kepotong.
- Dua jawaban yg datengnya mepet bisa saling tumpuk suaranya.
- Ga ada key ya ga ada suara. Kalau error, munculnya toast yg depannya `talk:`.

## Mau bikin sendiri?

<details>
<summary>Copy prompt ini ke Claude Code</summary>

```text
Bikinin mod Claude Code global di ~/.claude/skills/talk/ buat bacain jawaban kamu pakai Fish Audio TTS. Gw pakai Windows.

Cara kerjanya:
- Script PowerShell manggil POST https://api.fish.audio/v1/tts (header model: s3-pro-free, format mp3) terus muter hasilnya pakai winmm mciSendString. Teks dikirim lewat stdin sebagai UTF-8.
- API key dibaca dari env var FISH_API_KEY. Jangan pernah minta gw paste key di chat.
- Suara defaultnya mati, karena teks jawaban dikirim ke Fish Audio.

Perintah:
- /talk                      nyala, suara default
- /talk off                  mati
- /talk <id|nama>, <gaya>    pilih suara (nama dicari lewat GET /model) dan gaya bicara

Pembacaan:
- Lewati blok kode, tabel, dan link. Maksimal 600 karakter, potong di akhir kalimat.
- Selama nyala, tambahin aturan di system prompt: jawaban panjang dibuka ringkasan pendek, terus baris "Detailnya di bawah:". Yg dibaca cuma sampai baris itu.
- Muter suara ga boleh nahan giliran. Kalau gagal, munculin toast.

Abis itu validasi dan tes mod-nya, cek docs Fish Audio terbaru buat nama model gratisnya, terus kasih tau gw cara masang key-nya.
```

</details>

## FAQ

<details>
<summary><b>Gimana cara dapet API key Fish Audio?</b></summary>

1. Buka [fish.audio](https://fish.audio/app/developers/get-started/), daftar atau login.
2. Masuk ke halaman developer, bikin API key baru.
3. Langsung copy. anggep aja kaya password, jangan dibagi

</details>

<details>
<summary><b>Gw awam banget. Jalanin perintah PowerShell itu gimana?</b></summary>

1. Pencet tombol Windows, ketik `powershell`, terus buka **Windows PowerShell**.

<img src="assets/powershell-search.png" alt="Pencarian Windows dengan Windows PowerShell di urutan teratas" width="480">

2. Copy baris ini, terus paste di jendelanya (tinggal klik kanan):

```powershell
[Environment]::SetEnvironmentVariable('FISH_API_KEY', 'key-kamu', 'User')
```

3. Ganti `key-kamu` pakai API key lu. Tanda kutipnya jangan ikut kehapus.

<img src="assets/powershell-set-key.png" alt="Perintah di PowerShell, API key ditaruh di antara tanda kutip" width="100%">

4. Pencet **Enter**. Kalau ga muncul apa-apa berarti berhasil, tutup aja jendelanya.

key-nya kesimpen di akun Windows lu, jadi cukup sekali. abis restart juga masih ada

</details>

<details>
<summary><b>Udah diikutin semua tapi tetep ga bunyi</b></summary>

- Udah ketik `/talk` belum? suaranya mati sampai lu nyalain.
- Jalanin `/reload-plugins` atau buka sesi baru.
- Cek speaker lu ga lagi di-mute.
- Cari pesan yg depannya `talk:`, di situ ketulis salahnya di mana.

</details>

## Lisensi

[MIT](LICENSE). Proyek independen, ga terafiliasi sama Anthropic maupun Fish Audio.
