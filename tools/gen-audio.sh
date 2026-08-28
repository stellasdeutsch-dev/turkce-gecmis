#!/bin/bash
# ---------------------------------------------------------------
#  Озвучка для сайта «Два прошедших времени в турецком»
#
#  Турецкий — голос Yelda (tr_TR), русский — Milena (ru_RU).
#  Запуск:  bash tools/gen-audio.sh
#
#  Хочешь живой голос вместо системного — запиши mp3 с тем же
#  именем файла и положи в ту же папку. Код сайта сначала ищет
#  файл и только потом включает синтез речи браузера.
# ---------------------------------------------------------------
set -e
cd "$(dirname "$0")/.."
mkdir -p audio/tr audio/ru
MAN=$(mktemp); TMPD=$(mktemp -d)
trap 'rm -rf "$MAN" "$TMPD"' EXIT

python3 - "$MAN" <<'PY'
import sys
out = open(sys.argv[1], 'w', encoding='utf-8')
def add(d,v,s,t): out.write(f"{d}\t{v}\t{s}\t{t}\n")
tr = lambda s,t: add('tr','Yelda',s,t)
ru = lambda s,t: add('ru','Milena',s,t)

BACK, HARD = 'aıou', 'fstkçşhp'
H4 = lambda v: 'ı' if v in 'aı' else 'i' if v in 'ei' else 'u' if v in 'ou' else 'ü'
A2 = lambda v: 'a' if v in BACK else 'e'
PERS = ['ben','sen','o','biz','siz','onlar']

def di(k, lv, lc, pers, neg):
    negS = ('ma' if lv in BACK else 'me') if neg else ''
    vw = H4(negS[1] if neg else lv)
    d = 't' if (not neg and lc and lc in HARD) else 'd'
    PE = {'ben':'m','sen':'n','o':'','biz':'k','siz':'n'+vw+'z','onlar':'l'+A2(vw)+'r'}
    return k + negS + d + vw + PE[pers]

def mis(k, lv, lc, pers, neg):
    negS = ('ma' if lv in BACK else 'me') if neg else ''
    vw = H4(negS[1] if neg else lv)
    suf = 'm' + vw + 'ş'
    PE = {'ben':vw+'m','sen':'s'+vw+'n','o':'','biz':vw+'z','siz':'s'+vw+'n'+vw+'z','onlar':'l'+A2(vw)+'r'}
    return k + negS + suf + PE[pers]

# --- полное спряжение: 6 глаголов × 6 лиц × 2 времени × знак ---
VERBS = [('gel','gel','e','l'),('yap','yap','a','p'),('oku','oku','u',''),
         ('gör','gor','ö','r'),('git','git','i','t'),('konuş','konus','u','ş')]
for k, sl, lv, lc in VERBS:
    for p in PERS:
        for neg in (False, True):
            n = 'n' if neg else 'a'
            tr(f"p-{sl}-{p}-di-{n}",  di(k, lv, lc, p, neg))
            tr(f"p-{sl}-{p}-mis-{n}", mis(k, lv, lc, p, neg))

# --- машина оглушения: 3-е лицо -di ---
FS = [('gel','gel','e','l'),('al','al','a','l'),('oku','oku','u',''),('gör','gor','ö','r'),
      ('yap','yap','a','p'),('git','git','i','t'),('iç','ic','i','ç'),('konuş','konus','u','ş')]
for k, sl, lv, lc in FS:
    tr(f"fs-{sl}", di(k, lv, lc, 'o', False))

tr('fs-mis-yap','yapmış'); tr('fs-mis-git','gitmiş'); tr('fs-mis-ic','içmiş')
tr('neg-git','gitmedi');   tr('neg-yap','yapmadı');  tr('neg-ic','içmedi')

# --- события: свидетель / сплетня ---
EV = [('Murat gitti.','Murat gitmiş.'),
      ('Yağmur yağdı.','Yağmur yağmış.'),
      ('Ayşe evlendi.','Ayşe evlenmiş.'),
      ('Pastayı yedi.','Pastayı yemiş.'),
      ('Araba bozuldu.','Araba bozulmuş.')]
for i, (d, m) in enumerate(EV):
    tr(f"ev{i}-di", d); tr(f"ev{i}-mis", m)
tr('hero-di','Murat gitti.'); tr('hero-mis','Murat gitmiş.')

# --- улики ---
for s, t in [('cl-yagmur','Yağmur yağmış.'),('cl-pasta','Birisi pastamı yemiş.'),
             ('cl-uyu','Uyumuşum.'),('cl-icmis','Çok içmişim.'),
             ('cl-telefon','Telefonum kapanmış.'),('cl-unut','Anahtarı evde unutmuşum.')]:
    tr(s, t)

# --- сказки ---
tr('t-birvar','Bir varmış, bir yokmuş.')
tr('t-evvel','Evvel zaman içinde, kalbur saman içinde...')
tr('t-adam','Adam gelmiş, oturmuş, çayını içmiş ve gitmiş.')

# --- вопросы и прочее ---
for s, t in [('q-geldinmi','Geldin mi?'),('q-gelmismisin','Gelmiş misin?'),
             ('q-gordunmu','Gördün mü?'),('q-yaptinmi','Yaptın mı?'),
             ('q-gormusmusun','Görmüş müsün?'),('q-yapmismisin','Yapmış mısın?'),
             ('x-news','Deprem oldu.'),('x-rumor','Deprem olmuş.')]:
    tr(s, t)

# --- русские озвучки блоков ---
ru('n-intro','Я приехал в Анталью и через месяц уже неплохо болтал. Однажды сосед спросил, где Мурат. Я ответил: Мурат гитти. Мурат ушёл. Сосед посмотрел на меня внимательно и спросил: ты сам видел? Я говорю, нет, мне Эмре сказал. Он говорит: тогда не гитти, тогда гитмиш. В турецком нельзя просто сказать он ушёл. Надо сначала признаться, откуда ты это взял.')
ru('n-svidetel','Ди — это когда ты был там. Видел, слышал, участвовал. Факт, за который ты отвечаешь. Новости и история тоже сюда: там всё зафиксировано. Миш — это когда тебе передали, ты прочитал или догадался по следам. Турок этим слогом снимает с себя ответственность за факт. Событие одно, а предложение получается разное.')
ru('n-fistikci','Турки придумали имя, чтобы запомнить восемь букв. Фыстыкчы Шахап, торговец фисташками. В его имени сидят эф, эс, тэ, ка, че, ша, ха и пэ. Если корень кончается на одну из них, дэ в окончании глохнет и становится тэ. Скажи вслух япды — язык спотыкается. Поэтому япты. А миш не глохнет никогда, потому что в нём буква эм.')
ru('n-konstruktor','Здесь гласных не две, а четыре. Ы, и, у, ю. Какая встанет, решает последняя гласная корня. А и ы дают ы. Е и и дают и. О и у дают у. Ё и ю дают ю. Порядок кирпичей всегда один и тот же: корень, отрицание, время, лицо.')
ru('n-uliki','Самое неочевидное применение миш. Никто тебе ничего не рассказывал. Ты просто вошёл и увидел следы. Мокрый асфальт, пустая тарелка, разряженный ноутбук. Вывод по уликам — тоже миш. И главный поворот: уйумушум. Оказывается, я уснул. Миш про себя означает, что ты этого не заметил.')
ru('n-skazki','Бир вармыш, бир йокмуш. Так начинается каждая турецкая сказка. Буквально: одно было, одного не было. И всё в миш, потому что при этом никто из живых не присутствовал. Новости при этом идут через ди: там есть дата и съёмка. А слухи через миш.')
ru('n-vopros','Две ловушки. Первая: частица ми встаёт по-разному. Гельдин ми — в ди окончание лица прилипло к глаголу, а частица стоит после. Гельмиш мисин — в миш частица влезла вперёд и забрала лицо себе. Вторая ловушка: отрицание убивает оглушение. Гитти с двумя тэ, но гитмеди через дэ, потому что между корнем и окончанием встало ме.')
ru('n-glavnoe','Русский может врать бесплатно. У нас он ушёл звучит одинаково, видел ты это своими глазами или пересказываешь слух. В турецком так не выйдет: язык заставляет назвать источник ещё до того, как ты договорил слово.')
ru('n-shpargalka','Коротко. Ди — видел сам, отвечаешь за факт. Миш — с чужих слов или по следам. Фыстыкчы Шахап: восемь букв оглушают дэ до тэ. Четыре гласных — ы, и, у, ю — по последней гласной корня. Отрицание убивает оглушение. Миш не глохнет никогда, там нет дэ. И уйумушум значит: оказывается, я уснул.')
out.close()
PY

echo "▸ Файлов к генерации: $(wc -l < "$MAN" | tr -d ' ')"

# Рендерим последовательно: параллельный `say` конфликтует сам с собой.
# Второй проход добирает всё, что не получилось с первого раза.
render_pass () {
  local made=0
  while IFS=$'\t' read -r dir voice slug text; do
    [ -z "$slug" ] && continue
    [ -s "audio/$dir/$slug.mp3" ] && continue
    say -v "$voice" -o "$TMPD/x.aiff" "$text" 2>/dev/null || continue
    ffmpeg -y -loglevel error -i "$TMPD/x.aiff" -codec:a libmp3lame -b:a 64k -ac 1 "audio/$dir/$slug.mp3" 2>/dev/null || true
    rm -f "$TMPD/x.aiff"; made=$((made+1))
  done < "$MAN"
  echo "  проход: сделано $made"
}
render_pass
render_pass

MISSING=$(while IFS=$'\t' read -r dir voice slug text; do
  [ -n "$slug" ] && [ ! -s "audio/$dir/$slug.mp3" ] && echo "$slug"; done < "$MAN" | wc -l | tr -d ' ')
echo "✔ Готово: $(ls audio/tr | wc -l | tr -d ' ') турецких, $(ls audio/ru | wc -l | tr -d ' ') русских · не хватает: $MISSING"
