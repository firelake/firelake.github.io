# Regenerate the embedded offline corpus with PowerShell 7 and Node.js.
$ErrorActionPreference = 'Stop'
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$tangFile = (New-TemporaryFile).FullName
$ciFile = (New-TemporaryFile).FullName
try {
  $base = 'https://raw.githubusercontent.com/chinese-poetry/chinese-poetry/b8594f81a89752241442f2ce267d6f66f96704ee/'
  foreach ($item in @(@{ Path = '全唐诗/唐诗三百首.json'; File = $tangFile }, @{ Path = '宋词/宋词三百首.json'; File = $ciFile })) {
    $url = $base + (($item.Path.Split('/') | ForEach-Object { [Uri]::EscapeDataString($_) }) -join '/')
    curl.exe -fsS --retry 1 --max-time 25 $url -o $item.File
    if ($LASTEXITCODE -ne 0) { throw "Unable to download $($item.Path)" }
    $text = [IO.File]::ReadAllText($item.File)
    $simplified = [Microsoft.VisualBasic.Strings]::StrConv($text, [Microsoft.VisualBasic.VbStrConv]::SimplifiedChinese, 2052)
    [IO.File]::WriteAllText($item.File, $simplified, $OutputEncoding)
  }
  $env:DAYGLANCE_TANG_INPUT = $tangFile
  $env:DAYGLANCE_CI_INPUT = $ciFile
  $env:DAYGLANCE_INDEX = Join-Path (Split-Path $PSScriptRoot -Parent) 'index.html'
  @'
const fs = require('node:fs');
const assert = require('node:assert/strict');
const tang = JSON.parse(fs.readFileSync(process.env.DAYGLANCE_TANG_INPUT, 'utf8'));
const song = JSON.parse(fs.readFileSync(process.env.DAYGLANCE_CI_INPUT, 'utf8'));
const extraPoems = [
  ['静夜思','唐 · 李白','床前明月光，疑是地上霜。|举头望明月，低头思故乡。','月亮'],
  ['春晓','唐 · 孟浩然','春眠不觉晓，处处闻啼鸟。|夜来风雨声，花落知多少。','春天'],
  ['江雪','唐 · 柳宗元','千山鸟飞绝，万径人踪灭。|孤舟蓑笠翁，独钓寒江雪。','冬天 大雪'],
  ['望庐山瀑布','唐 · 李白','日照香炉生紫烟，遥看瀑布挂前川。|飞流直下三千尺，疑是银河落九天。','瀑布'],
  ['竹里馆','唐 · 王维','独坐幽篁里，弹琴复长啸。|深林人不知，明月来相照。','竹林'],
  ['登鹳雀楼','唐 · 王之涣','白日依山尽，黄河入海流。|欲穷千里目，更上一层楼。','黄河'],
  ['山行','唐 · 杜牧','远上寒山石径斜，白云生处有人家。|停车坐爱枫林晚，霜叶红于二月花。','秋天 霜降'],
  ['小池','宋 · 杨万里','泉眼无声惜细流，树阴照水爱晴柔。|小荷才露尖尖角，早有蜻蜓立上头。','夏天 立夏'],
  ['元日','宋 · 王安石','爆竹声中一岁除，春风送暖入屠苏。|千门万户曈曈日，总把新桃换旧符。','元日 春节'],
  ['清明','唐 · 杜牧','清明时节雨纷纷，路上行人欲断魂。|借问酒家何处有？牧童遥指杏花村。','清明 春雨'],
  ['除夜作','唐 · 高适','旅馆寒灯独不眠，客心何事转凄然。|故乡今夜思千里，霜鬓明朝又一年。','除夕 除夜 冬天'],
  ['端午','唐 · 文秀','节分端午自谁言，万古传闻为屈原。|堪笑楚江空渺渺，不能洗得直臣冤。','端午 夏天'],
  ['乞巧','唐 · 林杰','七夕今宵看碧霄，牵牛织女渡河桥。|家家乞巧望秋月，穿尽红丝几万条。','七夕'],
  ['十五夜望月寄杜郎中','唐 · 王建','中庭地白树栖鸦，冷露无声湿桂花。|今夜月明人尽望，不知秋思落谁家。','中秋 秋天 月亮'],
  ['天竺寺八月十五日夜桂子','唐 · 皮日休','玉颗珊珊下月轮，殿前拾得露华新。|至今不会天中事，应是嫦娥掷与人。','中秋 秋天 桂花'],
  ['九月九日忆山东兄弟','唐 · 王维','独在异乡为异客，每逢佳节倍思亲。|遥知兄弟登高处，遍插茱萸少一人。','重阳 秋天'],
  ['邯郸冬至夜思家','唐 · 白居易','邯郸驿里逢冬至，抱膝灯前影伴身。|想得家中夜深坐，还应说着远行人。','冬至 冬天'],
  ['春夜喜雨','唐 · 杜甫','好雨知时节，当春乃发生。|随风潜入夜，润物细无声。|野径云俱黑，江船火独明。|晓看红湿处，花重锦官城。','雨水 春天'],
  ['早春呈水部张十八员外·其一','唐 · 韩愈','天街小雨润如酥，草色遥看近却无。|最是一年春好处，绝胜烟柳满皇都。','雨水 春雨 早春'],
  ['绝句·迟日江山丽','唐 · 杜甫','迟日江山丽，春风花草香。|泥融飞燕子，沙暖睡鸳鸯。','春天'],
  ['游园不值','宋 · 叶绍翁','应怜屐齿印苍苔，小扣柴扉久不开。|春色满园关不住，一枝红杏出墙来。','春分 春天'],
  ['晓出净慈寺送林子方','宋 · 杨万里','毕竟西湖六月中，风光不与四时同。|接天莲叶无穷碧，映日荷花别样红。','小暑 夏天 西湖'],
  ['四时田园杂兴·梅子金黄杏子肥','宋 · 范成大','梅子金黄杏子肥，麦花雪白菜花稀。|日长篱落无人过，惟有蜻蜓蛱蝶飞。','芒种 夏天'],
  ['四时田园杂兴·昼出耘田夜绩麻','宋 · 范成大','昼出耘田夜绩麻，村庄儿女各当家。|童孙未解供耕织，也傍桑阴学种瓜。','小满 夏天'],
  ['惠崇春江晚景·其一','宋 · 苏轼','竹外桃花三两枝，春江水暖鸭先知。|蒌蒿满地芦芽短，正是河豚欲上时。','惊蛰 春天'],
  ['饮湖上初晴后雨·其二','宋 · 苏轼','水光潋滟晴方好，山色空蒙雨亦奇。|欲把西湖比西子，淡妆浓抹总相宜。','西湖 山水'],
  ['泊船瓜洲','宋 · 王安石','京口瓜洲一水间，钟山只隔数重山。|春风又绿江南岸，明月何时照我还。','立春 春天 月亮'],
  ['题西林壁','宋 · 苏轼','横看成岭侧成峰，远近高低各不同。|不识庐山真面目，只缘身在此山中。','山水'],
  ['梅花','宋 · 王安石','墙角数枝梅，凌寒独自开。|遥知不是雪，为有暗香来。','小寒 大寒 冬天 梅花'],
  ['墨梅','元 · 王冕','我家洗砚池头树，朵朵花开淡墨痕。|不要人夸好颜色，只留清气满乾坤。','冬天 梅花'],
  ['竹石','清 · 郑燮','咬定青山不放松，立根原在破岩中。|千磨万击还坚劲，任尔东西南北风。','竹林'],
  ['石灰吟','明 · 于谦','千锤万凿出深山，烈火焚烧若等闲。|粉骨碎身浑不怕，要留清白在人间。','咏物'],
  ['村居','清 · 高鼎','草长莺飞二月天，拂堤杨柳醉春烟。|儿童散学归来早，忙趁东风放纸鸢。','春天'],
  ['所见','清 · 袁枚','牧童骑黄牛，歌声振林樾。|意欲捕鸣蝉，忽然闭口立。','夏天'],
  ['咏鹅','唐 · 骆宾王','鹅，鹅，鹅，曲项向天歌。|白毛浮绿水，红掌拨清波。','咏物'],
  ['观沧海','东汉 · 曹操','东临碣石，以观沧海。|水何澹澹，山岛竦峙。|树木丛生，百草丰茂。|秋风萧瑟，洪波涌起。|日月之行，若出其中；|星汉灿烂，若出其里。|幸甚至哉，歌以咏志。','秋天 山水'],
  ['饮酒·其五','东晋 · 陶渊明','结庐在人境，而无车马喧。|问君何能尔？心远地自偏。|采菊东篱下，悠然见南山。|山气日夕佳，飞鸟相与还。|此中有真意，欲辨已忘言。','秋天 山水'],
  ['敕勒歌','北朝 · 民歌','敕勒川，阴山下。|天似穹庐，笼盖四野。|天苍苍，野茫茫，风吹草低见牛羊。','山水'],
  ['蒹葭','先秦 · 《诗经》','蒹葭苍苍，白露为霜。所谓伊人，在水一方。|溯洄从之，道阻且长。溯游从之，宛在水中央。|蒹葭萋萋，白露未晞。所谓伊人，在水之湄。|溯洄从之，道阻且跻。溯游从之，宛在水中坻。|蒹葭采采，白露未已。所谓伊人，在水之涘。|溯洄从之，道阻且右。溯游从之，宛在水中沚。','白露 秋天'],
  ['关雎','先秦 · 《诗经》','关关雎鸠，在河之洲。窈窕淑女，君子好逑。|参差荇菜，左右流之。窈窕淑女，寤寐求之。|求之不得，寤寐思服。悠哉悠哉，辗转反侧。|参差荇菜，左右采之。窈窕淑女，琴瑟友之。|参差荇菜，左右芼之。窈窕淑女，钟鼓乐之。','水'],
  ['寒食','唐 · 韩翃','春城无处不飞花，寒食东风御柳斜。|日暮汉宫传蜡烛，轻烟散入五侯家。','寒食 春天'],
  ['春江花月夜','唐 · 张若虚','春江潮水连海平，海上明月共潮生。|滟滟随波千万里，何处春江无月明！|江流宛转绕芳甸，月照花林皆似霰。|空里流霜不觉飞，汀上白沙看不见。|江天一色无纤尘，皎皎空中孤月轮。|江畔何人初见月？江月何年初照人？|人生代代无穷已，江月年年望相似。|不知江月待何人，但见长江送流水。|白云一片去悠悠，青枫浦上不胜愁。|谁家今夜扁舟子？何处相思明月楼？|可怜楼上月徘徊，应照离人妆镜台。|玉户帘中卷不去，捣衣砧上拂还来。|此时相望不相闻，愿逐月华流照君。|鸿雁长飞光不度，鱼龙潜跃水成文。|昨夜闲潭梦落花，可怜春半不还家。|江水流春去欲尽，江潭落月复西斜。|斜月沉沉藏海雾，碣石潇湘无限路。|不知乘月几人归，落月摇情满江树。','春天 月亮']
];
const extraCi = [
  ['虞美人·春花秋月何时了','南唐 · 李煜','春花秋月何时了？往事知多少。|小楼昨夜又东风，故国不堪回首月明中。|雕栏玉砌应犹在，只是朱颜改。|问君能有几多愁？恰似一江春水向东流。','月亮 春水'],
  ['相见欢·无言独上西楼','南唐 · 李煜','无言独上西楼，月如钩。|寂寞梧桐深院锁清秋。|剪不断，理还乱，是离愁。|别是一般滋味在心头。','秋天 月亮'],
  ['水调歌头·明月几时有','宋 · 苏轼','丙辰中秋，欢饮达旦，大醉，作此篇，兼怀子由。|明月几时有？把酒问青天。|不知天上宫阙，今夕是何年。|我欲乘风归去，又恐琼楼玉宇，高处不胜寒。|起舞弄清影，何似在人间。|转朱阁，低绮户，照无眠。|不应有恨，何事长向别时圆？|人有悲欢离合，月有阴晴圆缺，此事古难全。|但愿人长久，千里共婵娟。','中秋 月亮 秋天'],
  ['念奴娇·赤壁怀古','宋 · 苏轼','大江东去，浪淘尽，千古风流人物。|故垒西边，人道是，三国周郎赤壁。|乱石穿空，惊涛拍岸，卷起千堆雪。|江山如画，一时多少豪杰。|遥想公瑾当年，小乔初嫁了，雄姿英发。|羽扇纶巾，谈笑间，樯橹灰飞烟灭。|故国神游，多情应笑我，早生华发。|人生如梦，一尊还酹江月。','赤壁 山水'],
  ['如梦令·常记溪亭日暮','宋 · 李清照','常记溪亭日暮，沉醉不知归路。|兴尽晚回舟，误入藕花深处。|争渡，争渡，惊起一滩鸥鹭。','荷花 夏天'],
  ['如梦令·昨夜雨疏风骤','宋 · 李清照','昨夜雨疏风骤，浓睡不消残酒。|试问卷帘人，却道海棠依旧。|知否，知否？应是绿肥红瘦。','春天'],
  ['醉花阴·薄雾浓云愁永昼','宋 · 李清照','薄雾浓云愁永昼，瑞脑销金兽。|佳节又重阳，玉枕纱厨，半夜凉初透。|东篱把酒黄昏后，有暗香盈袖。|莫道不销魂，帘卷西风，人比黄花瘦。','重阳 秋天'],
  ['青玉案·元夕','宋 · 辛弃疾','东风夜放花千树，更吹落，星如雨。|宝马雕车香满路。凤箫声动，玉壶光转，一夜鱼龙舞。|蛾儿雪柳黄金缕，笑语盈盈暗香去。|众里寻他千百度。蓦然回首，那人却在，灯火阑珊处。','元宵 元夕'],
  ['破阵子·为陈同甫赋壮词以寄之','宋 · 辛弃疾','醉里挑灯看剑，梦回吹角连营。|八百里分麾下炙，五十弦翻塞外声，沙场秋点兵。|马作的卢飞快，弓如霹雳弦惊。|了却君王天下事，赢得生前身后名。可怜白发生！','边塞'],
  ['鹊桥仙·纤云弄巧','宋 · 秦观','纤云弄巧，飞星传恨，银汉迢迢暗度。|金风玉露一相逢，便胜却人间无数。|柔情似水，佳期如梦，忍顾鹊桥归路。|两情若是久长时，又岂在朝朝暮暮。','七夕'],
  ['生查子·元夕','宋 · 欧阳修（传）','去年元夜时，花市灯如昼。|月上柳梢头，人约黄昏后。|今年元夜时，月与灯依旧。|不见去年人，泪湿春衫袖。','元宵 元夕']
];
const variants = {牀:'床',爲:'为',髮:'发',後:'后',裡:'里',裏:'里',迴:'回',黏:'粘',沈:'沉',汎:'泛'};
const normalize = text => text.replace(/[牀爲髮後裡裏迴黏沈汎]/g,c=>variants[c]).replace(/[^\p{Script=Han}]/gu,'');
const tidy = text => text.replace(/\[([^\]]+)\]/g,'$1').replace(/[\s\u3000]+/g,'').replace(/[,!?;:]/g,c=>({',':'，','!':'！','?':'？',';':'；',':':'：'})[c]);
const genre = /^(?:鼓吹曲辞|横吹曲辞|相和歌辞|清商曲辞|琴曲歌辞|杂曲歌辞|近代曲辞|杂歌谣辞|新乐府辞|舞曲歌辞|郊庙歌辞)\s+/;
const thematicTag = /^(春天|夏天|秋天|冬天|春景|夏景|秋景|冬景|节日|节气|清明|中秋|七夕|重阳|端午|元宵|咏雪|梅花|莲花|荷花|月亮|黄河|山水|西湖|边塞)$/;
const incipit = text => text.split(/[，。！？；：\n]/)[0];
function sameTextVariant(a,b) {
  const tolerance = Math.max(2,Math.floor(Math.min(a.length,b.length)*.18));
  if (Math.abs(a.length-b.length)>tolerance) return false;
  let previous = Array.from({length:b.length+1},(_,i)=>i);
  for (let i=1;i<=a.length;i++) {
    const next = [i];
    for (let j=1;j<=b.length;j++) next.push(Math.min(next[j-1]+1,previous[j]+1,previous[j-1]+Number(a[i-1]!==b[j-1])));
    if (Math.min(...next)>tolerance) return false;
    previous = next;
  }
  return previous[b.length]<=tolerance;
}
function build(source, handmade, form, count) {
  const result = [];
  const signatures = [];
  function add([title,author,text,tags]) {
    const content = normalize(text);
    const writer = normalize(author.replace(/^.*? ·\s*/,'').replace(/（传）$/,''));
    const groups = text.split('\n').map(normalize).filter(line=>line.length>=10);
    const overlaps = signature => writer === signature.writer && groups.length >= 2 &&
      groups.length >= Math.ceil(signature.groups * .66) && groups.filter(line=>signature.content.includes(line)).length >= Math.ceil(groups.length * .66);
    if (signatures.some(s=>content===s.content ||
      (content.length>=14 && s.content.length>=14 && (content.startsWith(s.content.slice(0,14)) || s.content.includes(content) || content.includes(s.content))) ||
      (writer===s.writer && (title===s.title || content.slice(0,5)===s.content.slice(0,5) ||
        content.slice(-7)===s.content.slice(-7)) && sameTextVariant(content,s.content)) ||
      overlaps(s))) return;
    signatures.push({title,content,writer,groups:groups.length});
    result.push([title,author,text,tags,form]);
  }
  handmade.forEach(([title,author,text,tags])=>add([title,author,text.replaceAll('|','\n'),tags]));
  const ranked = source.map((row,index)=>({
    row,index,
    score:(row.tags??[]).reduce((n,tag)=>n+(/^[小初高].*古诗/.test(tag)?25:thematicTag.test(tag)?4:1),0) - Number(genre.test(row.title??''))
  })).sort((a,b)=>b.score-a.score||a.index-b.index);
  for (const {row} of ranked) {
    if (result.length===count) break;
    const text = row.paragraphs.map(tidy).filter(Boolean).join('\n');
    if (!text || /[□�]/u.test(text) || (row.author==='孟浩然' && row.title==='岁除夜有怀' && /三巴路/.test(text))) continue;
    const title = form==='词' ? `${row.rhythmic.replaceAll('・','·')}·${incipit(text)}`
      : row.title.replace(genre,'').replace(/\s+([一二三四五六七八九十]+)$/u,'·其$1').trim();
    const author = `${form==='词'?'宋':'唐'} · ${row.author}`;
    if (form==='词' && result.some(entry=>entry[1].replace(/（传）$/,'')===author &&
      normalize(entry[0].split('·')[0])===normalize(row.rhythmic) &&
      text.split('\n').slice(0,2).some(line=>[...normalize(incipit(line))].length>=5&&entry[2].includes(incipit(line))))) continue;
    add([title,author,text,(row.tags??[]).filter(tag=>thematicTag.test(tag)).join(' ')]);
  }
  assert.equal(result.length,count,`${form} count`);
  return result;
}
const data = [...build(tang,extraPoems,'诗',320), ...build(song,extraCi,'词',280)];
assert.equal(new Set(data.map(row=>normalize(row[2]))).size,600);
assert.ok(data.every(row=>row[0]&&row[1]&&normalize(row[2]).length>=10));
const titleCounts = new Map();
for (const [title,author] of data) {
  const key = `${title}|${author}`;
  titleCounts.set(key,(titleCounts.get(key)??0)+1);
}
for (const row of data) {
  if (titleCounts.get(`${row[0]}|${row[1]}`)>1) row[0] += `·${incipit(row[2])}`;
}
assert.equal(new Set(data.map(row=>`${row[0]}|${row[1]}`)).size,600);
for (const name of ['登高','将进酒','关雎','静夜思','清明','水调歌头·明月几时有','青玉案·元夕','鹊桥仙·纤云弄巧']) {
  assert.ok(data.some(row=>row[0]===name),`Missing ${name}`);
}
const path = process.env.DAYGLANCE_INDEX;
const html = fs.readFileSync(path,'utf8');
const slot = /(<script type="application\/json" id="poetry-data">)[\s\S]*?(<\/script>)/;
assert.ok(slot.test(html),'Missing embedded corpus slot');
const payload = `[\n${data.map(row=>JSON.stringify(row).replaceAll('<','\\u003c')).join(',\n')}\n]`;
fs.writeFileSync(path,html.replace(slot,(_,open,close)=>`${open}${payload}${close}`),'utf8');
console.log(`Embedded ${data.length} distinct public-domain works (320 poems, 280 ci).`);
'@ | node -
  if ($LASTEXITCODE -ne 0) { throw 'Poetry corpus validation failed' }
} finally {
  Remove-Item -LiteralPath $tangFile,$ciFile -ErrorAction Stop
}
