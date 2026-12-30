import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/hant_convert.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Nutrient explanations (GY 2026-12-22): one concise headline
/// under each bar, tap to expand the full official wording.
/// EFSA first; where EFSA sets nothing, IOM/WHO is cited and
/// labelled. Official wording only, no personal medical advice.
class NutrientInfo {
  final String headline;
  final String function;
  final String deficiency;
  final String excess;
  final String sources;
  final String caution;
  final String reference;
  const NutrientInfo({
    required this.headline,
    required this.function,
    required this.deficiency,
    required this.excess,
    required this.sources,
    required this.caution,
    required this.reference,
  });

  String get detailText =>
      '作用：$function\n不达标：$deficiency\n超出：$excess\n'
      '典型来源：$sources\n食用注意：$caution\n来源：$reference';
}

const Map<String, NutrientInfo> nutrientInfoById = {
  'energy': NutrientInfo(
    headline: '供身体活动与代谢；长期过剩可增重',
    function: 'EFSA以平均需要量表示能量需要，依年龄、性别、体型与身体活动水平而异。能量来自碳水化合物、脂肪、蛋白质、酒精等。',
    deficiency: '长期摄入低于消耗可致体重下降；EFSA未以单一缺乏症表述能量不足。',
    excess: 'EFSA未设能量可耐受最高摄入量（UL）；长期摄入高于消耗与体重增加相关。',
    sources: '各类食物与含能量饮料',
    caution: '标签能量为估算值，需结合活动量理解',
    reference: 'EFSA DRV',
  ),
  'protein': NutrientInfo(
    headline: '构成组织与酶；成人参考0.83克/公斤',
    function: '蛋白质提供氨基酸，用于维持、修复与合成身体组织及多种功能分子。EFSA成人人群参考摄入量为0.83克/公斤体重/日。',
    deficiency: '长期摄入不足不能满足氮平衡与组织维持需要；EFSA以平均需要量0.66克/公斤体重/日为评估基础。',
    excess: 'EFSA未设蛋白质UL；其意见认为成人摄入达参考量两倍被视为安全。',
    sources: '肉、鱼、蛋、奶、豆类、谷物',
    caution: '肾病等特殊情况不适用一般参考值',
    reference: 'EFSA DRV',
  ),
  'carbohydrates': NutrientInfo(
    headline: '主要能量来源；参考占能量45–60%',
    function: '碳水化合物是主要供能营养素，葡萄糖为脑等组织的重要燃料。EFSA成人参考摄入范围为总能量的45–60%。',
    deficiency: '摄入过低时身体可动员脂肪与蛋白质供能；IOM指出约50–100克/日可预防酮症，EFSA未设单一缺乏症。',
    excess: 'EFSA未设碳水化合物UL；过量危害取决于总能量、糖与食物类型，不能一概而论。',
    sources: '谷物、薯类、豆类、水果、奶',
    caution: '区分全谷物淀粉与添加糖来源',
    reference: 'EFSA DRV / IOM DRI',
  ),
  'fat': NutrientInfo(
    headline: '供能并助脂溶性维生素吸收；占20–35%',
    function: '脂肪供能、构成细胞膜，并参与脂溶性维生素吸收；必需脂肪酸须由饮食提供。EFSA成人总脂肪参考范围为总能量的20–35%。',
    deficiency: '总脂肪过低可使必需脂肪酸与脂溶性维生素摄入不足；EFSA未以单一缺乏症定义总脂肪不足。',
    excess: 'EFSA未设总脂肪UL；WHO建议总脂肪不超过总能量30%以帮助预防不健康增重。',
    sources: '植物油、坚果、鱼、肉、奶制品',
    caution: '脂肪能量密度高，注意总能量',
    reference: 'EFSA DRV / WHO',
  ),
  'saturatedFat': NutrientInfo(
    headline: '非必需脂肪；应尽可能低，护血脂',
    function: '饱和脂肪酸可由身体合成，饮食中并非必需。EFSA认为在营养充足饮食中应尽可能低。',
    deficiency: '官方未设需要量：EFSA明确其非饮食必需，无缺乏表述。',
    excess: '摄入与血LDL胆固醇升高呈剂量关系；EFSA未设UL，WHO建议不超过总能量10%（≤10%，恰达不算超）。',
    sources: '黄油、肥肉、奶酪、椰子油、棕榈油',
    caution: '常与加工肉、糕点同时出现',
    reference: 'EFSA DRV / WHO',
  ),
  'transFat': NutrientInfo(
    headline: '非必需脂肪；应尽可能低，护心血管',
    function: '反式脂肪酸并非饮食必需，EFSA未设参考摄入量，并认为应尽可能低。',
    deficiency: '官方未设需要量：EFSA明确其非饮食必需，无缺乏表述。',
    excess: '较高摄入与血胆固醇升高及心脏病风险相关；EFSA未设UL，WHO建议低于总能量1%。',
    sources: '部分氢化油、油炸与烘焙加工食品',
    caution: '查看配料表中的部分氢化油',
    reference: 'EFSA DRV / WHO',
  ),
  'fibre': NutrientInfo(
    headline: '助正常排便；成人适宜量25克/日',
    function: '膳食纤维有助于正常肠道功能，EFSA成人适宜摄入量为25克/日；较高摄入与较低心血管病、2型糖尿病风险相关。',
    deficiency: '摄入不足可不利于正常排便；EFSA未设以单一缺乏症定义的下限。',
    excess: 'EFSA未设膳食纤维UL；官方无明确过量危害表述。',
    sources: '全谷物、豆类、蔬菜、水果、坚果',
    caution: '突然大幅增加可致胃肠不适',
    reference: 'EFSA DRV',
  ),
  'sugars': NutrientInfo(
    headline: '总糖含天然糖；频繁高糖伤牙',
    function: '总糖包括食物中天然存在的糖与添加/游离糖。EFSA指出频繁摄入高糖食物增加龋齿风险，含糖饮料与增重相关。',
    deficiency: '官方未设需要量：糖非必需营养素，无缺乏表述。',
    excess: 'EFSA2022年认为证据不足以设总糖UL或安全量；添加与游离糖应尽可能低。',
    sources: '水果、奶、蜂蜜、甜食、含糖饮料',
    caution: '总糖不等于添加糖，需看来源',
    reference: 'EFSA UL意见（2022，未设UL）',
  ),
  'addedSugars': NutrientInfo(
    headline: '游离糖应尽可能低；无安全上限（本行显示已知下界）',
    function: '游离糖包括添加糖与蜂蜜、糖浆、果汁中的糖。本行只计已知下界，未知项另计，估算另列。EFSA认为应尽可能低。',
    deficiency: '官方未设需要量：添加糖非必需营养素，无缺乏表述。',
    excess: 'EFSA未设UL或安全量，证据关联肥胖、血脂异常等风险；WHO建议游离糖低于总能量10%，低于5%可能有额外益处。',
    sources: '含糖饮料、甜点、糖果、甜味酱料',
    caution: '蜂蜜、果汁中糖计入游离糖',
    reference: 'EFSA UL意见（2022，未设UL）/ WHO',
  ),
  'sodium': NutrientInfo(
    headline: '维持体液与神经功能；盐须限量',
    function: '钠参与体液容量分布、细胞溶质摄取及与钾共同形成膜电位。EFSA成人安全适宜摄入量为2.0克钠/日。',
    deficiency: 'EFSA以维持钠平衡为依据设安全适宜量，未以单一缺乏症表述一般人群钠不足。',
    excess: '钠摄入与血压升高直接相关；EFSA因数据不足未设UL，WHO建议盐低于5克/日（钠低于2克/日）。',
    sources: '食盐、酱油、加工肉、面包、奶酪',
    caution: '隐形盐常在加工食品与酱料中',
    reference: 'EFSA DRV / WHO',
  ),
  'potassium': NutrientInfo(
    headline: '助血压与神经肌肉；适宜量3.5克',
    function: '钾为必需矿物质，EFSA成人适宜摄入量为3500毫克/日，依据其对血压的有益作用及较低摄入与较高卒中风险的关联。',
    deficiency: '低于适宜量与较高血压、卒中风险相关；EFSA未确定平均需要量。',
    excess: 'EFSA因数据不足未设UL；官方未给出一般人群食物钾过量阈值。',
    sources: '豆类、土豆、香蕉、蔬菜、奶、鱼',
    caution: '肾病或用钾盐替代品者需遵医嘱',
    reference: 'EFSA DRV / WHO',
  ),
  'calcium': NutrientInfo(
    headline: '构成骨牙并助肌肉神经；防骨量流失',
    function:
        '钙是骨骼与牙齿矿化的主要成分，也参与肌肉收缩、神经传导与凝血。生效参考EFSA成人PRI 950毫克/日（65岁以上取IOM老年人RDA 1200毫克/日）；个人目标如1000毫克只作参考，不双判定。',
    deficiency: '长期摄入不足可损害骨矿化并增加骨质疏松风险（IOM口径）。',
    excess: 'EFSA成人UL为2500毫克/日；过高补充摄入与肾结石等风险相关（IOM口径）。',
    sources: '奶、酸奶、奶酪、带骨小鱼、钙强化食品',
    caution: '补充剂剂量应计入总摄入',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'magnesium': NutrientInfo(
    headline: '参与酶反应与肌肉神经；防不足',
    function: '镁是多种酶的辅因子，参与能量代谢、肌肉与神经功能。EFSA成人适宜摄入量为女性300、男性350毫克/日。',
    deficiency: '明显缺乏可出现肌肉痉挛、震颤等表现（IOM口径）；一般饮食缺乏较少见。',
    excess: 'EFSA UL为250毫克/日，仅适用于补充剂、水或添加食品中的易解离镁盐，不含食物天然镁；过量可致腹泻。',
    sources: '坚果、豆类、全谷物、绿叶菜、种子',
    caution: '肾功能不全者补充镁需遵医嘱',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'phosphorus': NutrientInfo(
    headline: '构成骨、细胞与ATP；通常不缺',
    function: '磷参与骨矿化、细胞膜、核酸与ATP等含磷化合物。EFSA成人适宜摄入量为550毫克/日。',
    deficiency: '饮食性缺乏罕见；官方无明确的一般人群缺乏表述，严重不足可影响骨骼（IOM口径）。',
    excess: 'EFSA因数据不足未设UL；官方未给出一般人群食物磷过量阈值。',
    sources: '奶、肉、鱼、蛋、豆类、谷物',
    caution: '加工食品含磷添加剂，肾病者需遵医嘱',
    reference: 'EFSA DRV（未设UL）',
  ),
  'iron': NutrientInfo(
    headline: '构成血红蛋白运氧；不足可贫血',
    function: '铁是血红蛋白与多种酶的成分，参与氧运输与能量代谢。EFSA成人参考摄入量为男性11、绝经前女性16毫克/日。',
    deficiency: '铁缺乏可致缺铁性贫血，表现为疲劳、面色苍白等（WHO/IOM口径）。',
    excess: 'EFSA因数据不足未设UL，2024年设成人安全摄入水平40毫克/日；高于此值不必然意味着有风险。',
    sources: '红肉、贝类、豆类、强化谷物、绿叶菜',
    caution: '植物铁吸收率较低，维C可促进吸收',
    reference: 'EFSA DRV / EFSA安全水平（2024，未设UL）',
  ),
  'zinc': NutrientInfo(
    headline: '参与酶、免疫与组织合成；防不足',
    function: '锌是多种酶与蛋白质的成分，参与免疫、DNA与蛋白质合成及伤口愈合。EFSA参考量依植酸摄入而异。',
    deficiency: '缺乏可致生长迟缓、免疫功能受损、伤口愈合延迟等（IOM口径）。',
    excess: 'EFSA成人UL为25毫克/日；长期过量可干扰铜吸收并降低铜状态。',
    sources: '牡蛎、肉、贝类、豆类、坚果、全谷物',
    caution: '高剂量补充剂可致铜缺乏',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'copper': NutrientInfo(
    headline: '参与酶与铁代谢；过量伤肝',
    function: '铜是多种酶的辅因子，参与能量产生、结缔组织形成与铁代谢。EFSA成人适宜摄入量为女性1.3、男性1.6毫克/日。',
    deficiency: '饮食性缺乏罕见，可致贫血与中性粒细胞减少等（IOM口径）。',
    excess: 'EFSA成人UL为5毫克/日；过量可致胃肠不适与肝损伤（IOM口径）。',
    sources: '肝脏、贝类、坚果、种子、全谷物、可可',
    caution: '过量锌补充可诱发铜缺乏',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'manganese': NutrientInfo(
    headline: '参与酶与骨代谢；缺乏罕见',
    function: '锰是多种酶的辅因子，参与骨形成与碳水化合物、氨基酸代谢。EFSA成人适宜摄入量为3毫克/日。',
    deficiency: '健康人群饮食性缺乏无明确官方表述，临床缺乏极罕见。',
    excess: 'EFSA因数据不足未设UL，2023年设成人安全摄入水平8毫克/日；过量主要见于非饮食暴露，神经毒性为IOM关注终点。',
    sources: '全谷物、坚果、豆类、茶、绿叶菜',
    caution: '补充剂与食物总量一并计算',
    reference: 'EFSA DRV / EFSA安全水平（2023，未设UL）',
  ),
  'molybdenum': NutrientInfo(
    headline: '多种酶的辅因子；缺乏极罕见',
    function: '钼是亚硫酸盐氧化酶、黄嘌呤氧化酶等酶的辅因子。EFSA成人适宜摄入量为65微克/日。',
    deficiency: '健康人群饮食性缺乏无明确官方表述，临床缺乏极罕见。',
    excess: 'EFSA成人UL为600微克/日；该上限基于生殖毒性终点（EFSA口径）。',
    sources: '豆类、谷物、坚果、肝脏、奶',
    caution: '普通饮食通常远低于上限',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'iodine': NutrientInfo(
    headline: '合成甲状腺激素；不足可致甲肿',
    function: '碘用于合成甲状腺激素，调节代谢与生长发育。EFSA成人适宜摄入量为150微克/日。',
    deficiency: '缺乏可致甲状腺肿、甲状腺功能减退，孕期严重缺乏损害胎儿神经发育（WHO口径）。',
    excess: 'EFSA成人UL为600微克/日；过量可扰乱甲状腺功能。',
    sources: '碘盐、海鱼、奶、蛋、海藻',
    caution: '海藻碘含量极高且波动大',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'selenium': NutrientInfo(
    headline: '抗氧化酶与甲状腺功能；勿过量',
    function: '硒是谷胱甘肽过氧化物酶等硒蛋白的成分，参与抗氧化防御与甲状腺激素代谢。EFSA成人适宜摄入量为70微克/日。',
    deficiency: '严重缺乏与克山病等相关（IOM口径）；一般人群缺乏较少见。',
    excess: 'EFSA2023年成人UL为255微克/日；过量可致脱发、指甲脆裂等硒中毒表现。',
    sources: '巴西坚果、海鲜、肉、蛋、谷物',
    caution: '巴西坚果硒含量高，少量即达上限附近',
    reference: 'EFSA DRV / EFSA UL（2023）',
  ),
  'fluoride': NutrientInfo(
    headline: '按上限管不凑建议量；茶与含氟水是主要变量',
    function:
        '氟参与牙釉质矿化。EFSA适宜摄入量约0.05mg/kg体重/日（男3.4/女2.9mg/日），但高于其2025年安全摄入水平，证据未收敛，故按上限管、不凑建议量。',
    deficiency: '官方未以单一缺乏症表述一般人群氟不足；普通饮食不用专门补。',
    excess: 'EFSA 2025安全摄入水平为3.3mg/日（安全水平非UL）；长期过量可致氟斑牙、氟骨症。',
    sources: '茶、含氟饮水、海产品',
    caution: '茶和含氟水是主要变量，普通饮食不用专门补',
    reference: 'EFSA安全摄入水平（2025，非UL）',
  ),
  'chloride': NutrientInfo(
    headline: '氯AI约3.1g/天，随钠一起控制即可',
    function: '氯是主要细胞外阴离子，参与体液与酸碱平衡。EFSA成人适宜摄入量约3.1g/日。',
    deficiency: '一般饮食下缺乏罕见，官方无明确缺乏表述。',
    excess: 'EFSA未设氯UL；日常随钠一起控制即可，不单独凑。',
    sources: '食盐及含盐加工食品',
    caution: '与钠同源，限盐即同步控制',
    reference: 'EFSA DRV（未设UL）',
  ),
  'chromium': NutrientInfo(
    headline: 'EFSA未设建议量，不必单独操心',
    function: '三价铬曾被认为参与糖代谢，EFSA评估后未确立其必需性与参考摄入量。',
    deficiency: 'EFSA未设建议量，无明确缺乏表述。',
    excess: 'EFSA未设UL；不必单独操心，普通饮食即可。',
    sources: '全谷物、肉类、啤酒酵母等（含量波动大）',
    caution: '无需为铬专门选食或补充',
    reference: 'EFSA DRV（未设参考量/UL）',
  ),
  'water': NutrientInfo(
    headline: '维持体液与体温；含食物中水',
    function: '水参与体温调节、物质运输与废物排出。EFSA成人总水适宜摄入量为女性2.0、男性2.5升/日，含食物与饮料中的水。',
    deficiency: '摄入不足可致脱水；EFSA以适宜摄入量表述，未设单一缺乏阈值。',
    excess: 'EFSA未设水UL；官方无明确一般人群过量阈值表述。',
    sources: '饮用水、饮料、汤、水果、蔬菜',
    caution: '高温与运动时需要量增加',
    reference: 'EFSA DRV（未设UL）',
  ),
  'alcohol': NutrientInfo(
    headline: '无安全饮酒量；越少越安全',
    function: '酒精非必需营养素，每克提供约7千卡能量。WHO2023年声明：没有不影响健康的安全饮酒量。',
    deficiency: '官方未设需要量：酒精非必需营养素，无缺乏表述。',
    excess: 'WHO指出风险自第一滴开始，酒精为1类致癌物，可致至少7种癌症，并增加肝病、心血管病与依赖风险；饮酒越多危害越大。',
    sources: '啤酒、葡萄酒、烈酒等酒精饮料',
    caution: '孕期、驾驶与服药时风险更高',
    reference: 'WHO（2023）',
  ),
  'cholesterol': NutrientInfo(
    headline: '身体可自制；饱和脂肪影响更大',
    function: '胆固醇是细胞膜与激素合成所需物质，可由身体合成，饮食中并非必需。EFSA未设其参考摄入量。',
    deficiency: '官方未设需要量：EFSA明确其非饮食必需，无缺乏表述。',
    excess: '膳食胆固醇与血LDL胆固醇呈剂量关系，但EFSA指出饱和脂肪是主要饮食决定因素；EFSA未设胆固醇UL或参考值。',
    sources: '蛋黄、内脏、贝类、肉、奶制品',
    caution: '只看胆固醇会漏掉饱和脂肪',
    reference: 'EFSA DRV（2010，未设参考值/UL）',
  ),
  'vitaminA': NutrientInfo(
    headline: '护眼与免疫；预成型维A过量伤肝、孕期尤慎',
    function: 'EFSA口径：维生素A参与正常视觉、免疫与细胞分化，类胡萝卜素中β-胡萝卜素可转化为维生素A。',
    deficiency: '长期不足可致夜盲、干眼及感染风险上升（WHO/EFSA表述）。',
    excess:
        '预成型维生素A（视黄醇）EFSA UL为成人3000µg RE/日，过量可致肝损伤并增加胎儿畸形风险；β-胡萝卜素EFSA未设UL。',
    sources: '肝、蛋黄、奶制品；胡萝卜、红薯、深绿叶菜（含类胡萝卜素）',
    caution: '孕期慎食肝及高剂量视黄醇补充剂；吸烟者慎用大剂量β-胡萝卜素补充剂。',
    reference: 'EFSA DRV / EFSA UL；WHO',
  ),
  'vitaminD': NutrientInfo(
    headline: '助钙吸收护骨骼；过量致高钙血症',
    function: 'EFSA口径：维生素D促进钙磷吸收，维持正常骨骼、牙齿与肌肉功能。',
    deficiency: '不足可致儿童佝偻病、成人骨软化及骨量丢失。',
    excess: 'EFSA UL为成人100µg/日，过量可致高钙血症、高钙尿及肾损害。',
    sources: '油性鱼、蛋黄、强化奶；皮肤日晒合成',
    caution: '补充剂与强化食品合计勿长期超UL；日晒不计入膳食量。',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'vitaminE': NutrientInfo(
    headline: '抗氧化护细胞；大剂量增出血倾向',
    function: 'EFSA口径：维生素E（α-生育酚）保护细胞免于氧化应激损伤。',
    deficiency: '缺乏罕见，多见于脂肪吸收障碍，可致神经肌肉与视网膜损害。',
    excess: 'EFSA UL为成人300mg/日，主要基于出血风险增加。',
    sources: '植物油、坚果、种子、深绿叶菜',
    caution: '抗凝/抗血小板用药者慎用大剂量补充剂。',
    reference: 'EFSA DRV / EFSA UL',
  ),
  'vitaminK1': NutrientInfo(
    headline: '助凝血与骨蛋白；抗凝药者量需稳定',
    function: 'EFSA口径：维生素K参与正常凝血及骨骼蛋白羧化，K1主要来自植物。',
    deficiency: '不足可致凝血时间延长与出血风险上升。',
    excess: 'EFSA未设上限（数据不足以定UL），未定不等于任意量安全。',
    sources: '深绿叶菜、十字花科蔬菜、植物油',
    caution: '服用华法林等维生素K拮抗剂者应保持摄入稳定并遵医嘱。',
    reference: 'EFSA DRV（AI）；EFSA UL未设',
  ),
  'vitaminC': NutrientInfo(
    headline: '助胶原与铁吸收；大剂量易致肠胃不适',
    function: 'EFSA口径：维生素C参与胶原形成、免疫功能，并促进非血红素铁吸收。',
    deficiency: '长期严重不足可致坏血病（牙龈出血、伤口愈合差等）。',
    excess: 'EFSA未设UL（数据不足）；IOM UL为成人2000mg/日，软上限依据为肠胃不适（腹泻、恶心等），非EFSA官方上限。',
    sources: '柑橘、猕猴桃、甜椒、西兰花、草莓',
    caution: '本项以IOM 2g为软上限标注；大剂量补充剂易致肠胃不适。',
    reference: 'EFSA DRV；EFSA UL未设；IOM DRI UL 2000mg',
  ),
  'vitaminB1': NutrientInfo(
    headline: '助能量代谢与神经；缺乏致脚气病',
    function: 'EFSA口径：硫胺素参与正常能量代谢、神经与心脏功能。',
    deficiency: '缺乏可致脚气病及Wernicke脑病（神经与心血管症状）。',
    excess: 'EFSA未设上限（数据不足以定UL），食物来源未见明确毒性表述。',
    sources: '全谷物、猪肉、豆类、坚果',
    caution: '精制谷物为主、饮酒多者更需注意来源多样。',
    reference: 'EFSA DRV；EFSA UL未设；WHO',
  ),
  'vitaminB2': NutrientInfo(
    headline: '助能量与铁代谢；缺乏致口角炎',
    function: 'EFSA口径：核黄素参与能量代谢、红细胞维护及铁代谢，并护皮肤黏膜。',
    deficiency: '缺乏可致口角炎、舌炎、脂溢性皮炎等。',
    excess: 'EFSA未设上限（数据不足以定UL），未定不等于任意量安全。',
    sources: '奶制品、蛋、肉类、深绿叶菜',
    caution: '核黄素对光敏感，奶类避光保存。',
    reference: 'EFSA DRV；EFSA UL未设',
  ),
  'niacin': NutrientInfo(
    headline: '助能量代谢；烟酸大剂量致潮红',
    function: 'EFSA口径：烟酸（烟酸/烟酰胺）经NAD/NADP参与正常能量代谢与皮肤黏膜维护。',
    deficiency: '缺乏可致糙皮病（皮炎、腹泻、痴呆）。',
    excess: 'EFSA UL：烟酸10mg/日（潮红）、烟酰胺900mg/日（成人）；IOM UL 35mg/日仅计补充/强化来源。',
    sources: '肉类、鱼、全谷物、花生；色氨酸可转化',
    caution: '区分烟酸与烟酰胺形式；大剂量烟酸勿自行服用。',
    reference: 'EFSA DRV / EFSA UL；IOM DRI',
  ),
  'pantothenicAcid': NutrientInfo(
    headline: '助辅酶A与能量代谢；缺乏罕见',
    function: 'EFSA口径：泛酸为辅酶A组分，参与正常能量代谢与类固醇激素合成。',
    deficiency: '缺乏罕见，EFSA无明确缺乏病表述；实验性缺乏可见疲劳、感觉异常。',
    excess: 'EFSA未设上限（数据不足以定UL），未定不等于任意量安全。',
    sources: '肉类、蛋、全谷物、豆类（分布广泛）',
    caution: '食物中广泛存在，一般无需大剂量补充。',
    reference: 'EFSA DRV（AI）；EFSA UL未设',
  ),
  'vitaminB6': NutrientInfo(
    headline: '助氨基酸代谢；过量致周围神经病变',
    function: 'EFSA口径：维生素B6参与氨基酸、糖原与同型半胱氨酸代谢及神经递质合成。',
    deficiency: '缺乏可致皮炎、舌炎、贫血，严重时惊厥。',
    excess: 'EFSA 2023年UL为成人12mg/日，关键效应为周围神经病变。',
    sources: '肉类、鱼、土豆、香蕉、全谷物',
    caution: '补充剂叠加易超UL，留意手足麻木刺痛等官方警示症状。',
    reference: 'EFSA DRV / EFSA UL（2023）',
  ),
  'biotin': NutrientInfo(
    headline: '助宏量营养代谢；大剂量干扰化验',
    function: 'EFSA口径：生物素为羧化酶辅因子，参与宏量营养素代谢并维护皮肤头发。',
    deficiency: '缺乏罕见，可致皮炎、脱发、结膜炎等。',
    excess: 'EFSA未设上限（数据不足以定UL）；大剂量可干扰部分实验室检测结果。',
    sources: '蛋黄、肝、坚果、豆类、全谷物',
    caution: '抽血化验前告知大剂量生物素补充剂使用。',
    reference: 'EFSA DRV（AI）；EFSA UL未设',
  ),
  'folate': NutrientInfo(
    headline: '助细胞分裂；孕早期不足增神经管缺陷',
    function: 'EFSA口径：叶酸参与细胞分裂、红细胞形成与同型半胱氨酸代谢。',
    deficiency: '不足可致巨幼细胞贫血，孕早期不足增加胎儿神经管缺陷风险。',
    excess: 'EFSA UL为合成叶酸1000µg/日（成人），主要为掩盖维生素B12缺乏的贫血表现；食物叶酸无此UL。',
    sources: '深绿叶菜、豆类、柑橘、强化谷物',
    caution: 'UL仅计补充/强化叶酸；备孕人群遵官方叶酸建议。',
    reference: 'EFSA DRV / EFSA UL；WHO',
  ),
  'vitaminB12': NutrientInfo(
    headline: '助红细胞与神经；素食者易不足',
    function: 'EFSA口径：维生素B12参与红细胞形成、神经功能与同型半胱氨酸代谢。',
    deficiency: '缺乏可致巨幼细胞贫血及神经损害（麻木、认知改变）。',
    excess: 'EFSA未设上限（无明确不良效应定UL），未定不等于任意量安全。',
    sources: '肉、鱼、蛋、奶制品；强化食品',
    caution: '纯素饮食及吸收障碍者需留意强化食品/补充来源。',
    reference: 'EFSA DRV（AI）；EFSA UL未设',
  ),
  'choline': NutrientInfo(
    headline: '助肝脂代谢与细胞膜；不足伤肝',
    function: 'EFSA口径：胆碱参与细胞膜结构、脂质转运与乙酰胆碱合成，内源合成不足以覆盖需要。',
    deficiency: '极低摄入可致肝功能障碍（脂肪肝）与肌肉损伤（EFSA耗竭研究表述）。',
    excess: 'EFSA未设UL；IOM UL为成人3500mg/日，依据为低血压、鱼腥体味等。',
    sources: '蛋、肝、肉类、大豆、花生',
    caution: 'EFSA AI成人400mg/日；大剂量补充剂参照IOM上限标注。',
    reference: 'EFSA DRV（AI）；EFSA UL未设；IOM DRI UL',
  ),
  'omega3': NutrientInfo(
    headline: 'EPA/DHA护心脏；大剂量补充慎出血',
    function: 'EFSA口径：EPA+DHA有助于正常心脏功能，DHA为脑与视网膜结构成分，ALA为必需脂肪酸。',
    deficiency: 'EFSA无明确缺乏病表述；ALA不足可致皮肤等必需脂肪酸缺乏表现。',
    excess: 'EFSA未设UL；EFSA认为成人补充EPA+DHA合计至5g/日未见安全担忧（出血等）。',
    sources: '油性鱼（EPA/DHA）；亚麻籽、奇亚籽、核桃（ALA）',
    caution: 'EFSA AI：EPA+DHA 250mg/日、ALA占能量0.5%；鱼类兼顾甲基汞。',
    reference: 'EFSA DRV（AI）；EFSA UL未设',
  ),
  'caffeine': NutrientInfo(
    headline: '非必需兴奋剂；成人每日400mg内无担忧',
    function: '无营养必需作用；为中枢兴奋剂，EFSA仅作安全性评估。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA：非孕成人习惯摄入≤400mg/日、单次≤200mg不引安全担忧；孕期≤200mg/日；过量可致失眠、心悸等。',
    sources: '咖啡、茶、能量饮料、可乐、巧克力',
    caution: '睡前摄入易扰睡眠；儿童青少年按3mg/kg体重/日参考。',
    reference: 'EFSA安全性意见（2015）',
  ),
  'methylmercury': NutrientInfo(
    headline: '无营养作用；伤胎儿与儿童神经发育',
    function: '无营养作用，为鱼类中累积的污染物。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA TWI为1.3µg/kg体重/周，关键效应为神经发育毒性，胎儿与儿童最敏感。',
    sources: '大型掠食性鱼（鲨鱼、剑鱼、金枪鱼等）',
    caution: '孕期与儿童限制高汞鱼，选低汞鱼兼顾Omega-3。',
    reference: 'EFSA CONTAM TWI',
  ),
  'cadmium': NutrientInfo(
    headline: '无营养作用；累积伤肾与骨',
    function: '无营养作用，为环境污染物，在肾脏累积。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA TWI为2.5µg/kg体重/周，关键效应为肾小管功能损害，并关联骨密度降低。',
    sources: '谷物、土豆、蔬菜；贝类、动物内脏',
    caution: '长期暴露为主，饮食多样化；吸烟亦为重要来源。',
    reference: 'EFSA CONTAM TWI',
  ),
  'inorganicArsenic': NutrientInfo(
    headline: '无营养作用；致癌物越低越好',
    function: '无营养作用，为基因毒性致癌污染物。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA未设安全阈值（MOE法），长期暴露与皮肤、膀胱、肺癌及皮肤病变关联。',
    sources: '大米及米制品、饮水、某些海藻',
    caution: '大米多样化主食、煮饭多水可降含量（官方减暴露建议）。',
    reference: 'EFSA CONTAM（2024更新，MOE）',
  ),
  'lead': NutrientInfo(
    headline: '无营养作用；无安全阈值伤神经肾血压',
    function: '无营养作用，为环境污染物。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA认为关键效应无阈值证据：儿童神经发育、成人收缩压升高与慢性肾病，用BMDL/MOE评估。',
    sources: '谷物、蔬菜、饮水；环境粉尘',
    caution: '儿童与孕期最敏感，暴露应尽可能降低。',
    reference: 'EFSA CONTAM（BMDL/MOE）',
  ),
  'acrylamide': NutrientInfo(
    headline: '无营养作用；高温淀粉食物中生成',
    function: '无营养作用，为高温低水分烹调淀粉食物时生成的加工污染物。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA：动物研究示致癌性，人类证据未确立；按基因毒性致癌物以MOE评估，暴露应降低。',
    sources: '炸薯条、薯片、咖啡、饼干、烤面包',
    caution: '煎炸烘烤至金黄勿焦褐（官方减暴露建议）。',
    reference: 'EFSA CONTAM（MOE）',
  ),
  'pah': NutrientInfo(
    headline: '无营养作用；烟熏烧烤中致癌污染物',
    function: '无营养作用，为不完全燃烧生成的污染物，以PAH4为指示物。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA：PAH具基因毒性与致癌性，无安全阈值，以MOE评估，高暴露消费者为潜在担忧。',
    sources: '烟熏/烧烤肉鱼、谷物、植物油',
    caution: '减少焦糊、避免油脂滴火冒烟。',
    reference: 'EFSA CONTAM（MOE）',
  ),
  'nitrite': NutrientInfo(
    headline: '防腐护色添加剂；过量致高铁血红蛋白',
    function: '无营养作用；作食品添加剂（E249-E250）防腐护色，抑制肉毒杆菌。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA ADI为0.07mg/kg体重/日，关键效应为高铁血红蛋白血症；并可形成亚硝胺。',
    sources: '腌制肉制品（火腿、香肠）；蔬菜硝酸盐体内转化',
    caution: '加工肉适量；婴幼儿对高铁血红蛋白更敏感。',
    reference: 'EFSA食品添加剂再评估 ADI（2017）',
  ),
  'sulfite': NutrientInfo(
    headline: '防腐抗氧化添加剂；哮喘者易反应',
    function: '无营养作用；作食品添加剂（E220-E228）防腐抗氧化。',
    deficiency: '无营养作用，不存在缺乏危害。',
    excess: 'EFSA 2022年因数据不足撤回临时ADI，改MOE评估并示高消费者有安全担忧；敏感者可致支气管痉挛。',
    sources: '葡萄酒、干果、腌制食品、加工土豆',
    caution: '哮喘/亚硫酸盐敏感者看标签（过敏原标注）。',
    reference: 'EFSA食品添加剂再评估（2022，ADI撤回/MOE）',
  ),
};

/// Budget nutrientIds that share one explanation entry.
const Map<String, String> _infoAliases = {
  'vitaminAPreformed': 'vitaminA',
  'carotenoids': 'vitaminA',
  'niacinNE': 'niacin',
  'nicotinamide': 'niacin',
  'nicotinicAcid': 'niacin',
  'folateDFE': 'folate',
  'folicAcidSynthetic': 'folate',
  'omega3EpaDha': 'omega3',
  'alphaLinolenicAcid': 'omega3',
  'linoleicAcid': 'omega3',
  'polycyclicAromaticHydrocarbons': 'pah',
  'sugars': 'sugars',
  'salt': 'sodium',
};

NutrientInfo? nutrientInfoFor(String nutrientId) =>
    nutrientInfoById[nutrientId] ?? nutrientInfoById[_infoAliases[nutrientId]];

/// Locale-aware headline/detail (fix26.48, row27): Spanish and
/// English rows must never show the Chinese explanation text.
/// The es/en texts below mirror the Simplified originals —
/// same institution, same numbers, same judging caliber, no
/// new figures. Simplified Chinese is unchanged; Traditional
/// glyph-converts the Simplified text (fix26.48 row27).
String? nutrientInfoHeadlineText(Locale locale, String nutrientId) {
  final info = nutrientInfoFor(nutrientId);
  if (info == null) return null;
  final code = locale.languageCode;
  if (code == 'zh') {
    return uiIsTraditionalChinese(locale)
        ? toTraditionalGlyphs(info.headline)
        : info.headline;
  }
  final id = _canonicalInfoId(nutrientId);
  if (code == 'es') {
    return _nutrientHeadlineEs[id] ?? 'Nota oficial del nutriente';
  }
  return _nutrientHeadlineEn[id] ?? 'Official nutrient note';
}

String? nutrientInfoDetailText(Locale locale, String nutrientId) {
  final info = nutrientInfoFor(nutrientId);
  if (info == null) return null;
  final code = locale.languageCode;
  if (code == 'zh') {
    return uiIsTraditionalChinese(locale)
        ? toTraditionalGlyphs(info.detailText)
        : info.detailText;
  }
  final id = _canonicalInfoId(nutrientId);
  if (code == 'es') {
    return _nutrientDetailEs[id] ??
        'Función: ver la nota oficial de este nutriente.\n'
            'Fuente: EFSA / IOM / WHO según la fila.';
  }
  return _nutrientDetailEn[id] ??
      'Function: see the official note for this nutrient.\n'
          'Source: EFSA / IOM / WHO as labelled on the row.';
}

String _canonicalInfoId(String nutrientId) =>
    nutrientInfoById.containsKey(nutrientId)
    ? nutrientId
    : (_infoAliases[nutrientId] ?? nutrientId);

const Map<String, String> _nutrientHeadlineEn = {
  'energy': 'Fuels activity and metabolism; long-term excess adds weight',
  'protein': 'Builds tissue and enzymes; adult reference 0.83 g/kg',
  'carbohydrates': 'Main energy source; reference 45-60% of energy',
  'fat': 'Energy and fat-soluble vitamin uptake; 20-35% of energy',
  'saturatedFat': 'Not essential; as low as possible for blood lipids',
  'transFat': 'Not essential; as low as possible for heart health',
  'fibre': 'Helps normal bowel function; adult AI 25 g/day',
  'sugars': 'Total sugars include natural sugars; frequent sugar harms teeth',
  'addedSugars':
      'Free sugars as low as possible; no safe cap (known lower bound shown)',
  'sodium': 'Fluid and nerve function; salt must be limited',
  'potassium': 'Blood pressure and neuromuscular function; AI 3.5 g',
  'calcium': 'Bone, teeth, muscle and nerves; guards bone mass',
  'magnesium': 'Enzyme reactions, muscle and nerves; avoid shortfall',
  'phosphorus': 'Bone, cells and ATP; rarely lacking',
  'iron': 'Haemoglobin and oxygen transport; lack can cause anaemia',
  'zinc': 'Enzymes, immunity and tissue synthesis; avoid shortfall',
  'copper': 'Enzymes and iron metabolism; excess harms the liver',
  'manganese': 'Enzymes and bone metabolism; deficiency is rare',
  'molybdenum': 'Cofactor of several enzymes; deficiency is very rare',
  'iodine': 'Thyroid hormone synthesis; lack can cause goitre',
  'selenium': 'Antioxidant enzymes and thyroid; do not overdo it',
  'fluoride':
      'Managed by the cap, not a target; tea and fluoridated water vary most',
  'chloride': 'Chloride AI about 3.1 g/day; control it together with sodium',
  'chromium': 'EFSA set no recommended amount; no need to track it alone',
  'water': 'Fluid balance and temperature; includes food water',
  'alcohol': 'No safe amount of alcohol; less is safer',
  'cholesterol': 'The body makes its own; saturated fat matters more',
  'vitaminA':
      'Vision and immunity; preformed vitamin A excess harms liver, caution in pregnancy',
  'vitaminD': 'Calcium uptake and bone; excess causes hypercalcaemia',
  'vitaminE':
      'Antioxidant cell protection; large doses raise bleeding tendency',
  'vitaminK1':
      'Clotting and bone proteins; keep intake steady on anticoagulants',
  'vitaminC': 'Collagen and iron uptake; large doses upset the gut',
  'vitaminB1': 'Energy metabolism and nerves; lack causes beriberi',
  'vitaminB2': 'Energy and iron metabolism; lack causes mouth-corner sores',
  'niacin': 'Energy metabolism; large nicotinic-acid doses cause flushing',
  'pantothenicAcid': 'Coenzyme A and energy metabolism; deficiency is rare',
  'vitaminB6': 'Amino-acid metabolism; excess causes peripheral neuropathy',
  'biotin': 'Macronutrient metabolism; large doses disturb lab tests',
  'folate': 'Cell division; early-pregnancy lack raises neural-tube defects',
  'vitaminB12': 'Red cells and nerves; vegetarians run short easily',
  'choline': 'Liver fat metabolism and membranes; lack harms the liver',
  'omega3': 'EPA/DHA support the heart; large supplements, mind bleeding',
  'caffeine': 'Non-essential stimulant; up to 400 mg/day in adults, no concern',
  'methylmercury': 'No nutrient role; harms fetal and child neurodevelopment',
  'cadmium': 'No nutrient role; accumulates and harms kidney and bone',
  'inorganicArsenic': 'No nutrient role; carcinogen, lower is better',
  'lead':
      'No nutrient role; no safe threshold, harms nerves, kidney, blood pressure',
  'acrylamide': 'No nutrient role; forms in high-heat starchy foods',
  'pah': 'No nutrient role; carcinogenic pollutant in smoke and grilling',
  'nitrite':
      'Preservative and colour additive; excess causes methaemoglobinaemia',
  'sulfite':
      'Preservative/antioxidant additive; people with asthma react easily',
};

const Map<String, String> _nutrientHeadlineEs = {
  'energy':
      'Energía para actividad y metabolismo; el exceso prolongado engorda',
  'protein': 'Forma tejidos y enzimas; referencia adulta 0,83 g/kg',
  'carbohydrates':
      'Principal fuente de energía; referencia 45-60% de la energía',
  'fat': 'Energía y absorción de vitaminas liposolubles; 20-35% de la energía',
  'saturatedFat': 'No esencial; lo más bajo posible por los lípidos en sangre',
  'transFat': 'No esencial; lo más bajo posible por el corazón',
  'fibre': 'Ayuda al tránsito normal; IA adulta 25 g/día',
  'sugars':
      'El azúcar total incluye el natural; el azúcar frecuente daña los dientes',
  'addedSugars':
      'Azúcares libres lo más bajos posible; sin tope seguro (mínimo conocido)',
  'sodium': 'Líquidos y función nerviosa; la sal debe limitarse',
  'potassium': 'Presión arterial y función neuromuscular; IA 3,5 g',
  'calcium': 'Hueso, dientes, músculo y nervios; protege la masa ósea',
  'magnesium':
      'Reacciones enzimáticas, músculo y nervios; evita quedarte corto',
  'phosphorus': 'Hueso, células y ATP; rara vez falta',
  'iron': 'Hemoglobina y transporte de oxígeno; su falta puede dar anemia',
  'zinc': 'Enzimas, inmunidad y síntesis de tejidos; evita quedarte corto',
  'copper': 'Enzimas y metabolismo del hierro; el exceso daña el hígado',
  'manganese': 'Enzimas y metabolismo óseo; la deficiencia es rara',
  'molybdenum': 'Cofactor de varias enzimas; la deficiencia es muy rara',
  'iodine': 'Síntesis de hormonas tiroideas; su falta puede dar bocio',
  'selenium': 'Enzimas antioxidantes y tiroides; no te pases',
  'fluoride':
      'Se gestiona por el tope, no por una meta; té y agua fluorada varían más',
  'chloride': 'IA de cloruro aprox. 3,1 g/día; contrólalo junto con el sodio',
  'chromium': 'EFSA no fijó cantidad recomendada; no hace falta vigilarlo solo',
  'water':
      'Equilibrio de líquidos y temperatura; incluye el agua de los alimentos',
  'alcohol': 'No hay cantidad segura de alcohol; menos es más seguro',
  'cholesterol': 'El cuerpo fabrica el suyo; la grasa saturada importa más',
  'vitaminA':
      'Visión e inmunidad; el exceso de vitamina A preformada daña el hígado, cuidado en embarazo',
  'vitaminD': 'Absorción de calcio y hueso; el exceso causa hipercalcemia',
  'vitaminE':
      'Protección antioxidante celular; dosis grandes aumentan el sangrado',
  'vitaminK1':
      'Coagulación y proteínas óseas; ingesta estable con anticoagulantes',
  'vitaminC':
      'Colágeno y absorción de hierro; dosis grandes molestan el intestino',
  'vitaminB1': 'Metabolismo energético y nervios; su falta causa beriberi',
  'vitaminB2': 'Metabolismo energético y del hierro; su falta da boqueras',
  'niacin':
      'Metabolismo energético; dosis grandes de ácido nicotínico dan rubor',
  'pantothenicAcid':
      'Coenzima A y metabolismo energético; la deficiencia es rara',
  'vitaminB6':
      'Metabolismo de aminoácidos; el exceso causa neuropatía periférica',
  'biotin': 'Metabolismo de macronutrientes; dosis grandes alteran análisis',
  'folate':
      'División celular; su falta al inicio del embarazo aumenta defectos del tubo neural',
  'vitaminB12': 'Glóbulos rojos y nervios; en vegetarianos falta fácil',
  'choline':
      'Metabolismo graso del hígado y membranas; su falta daña el hígado',
  'omega3': 'EPA/DHA apoyan el corazón; suplementos grandes, ojo al sangrado',
  'caffeine':
      'Estimulante no esencial; hasta 400 mg/día en adultos, sin preocupación',
  'methylmercury':
      'Sin función nutricional; daña el neurodesarrollo fetal e infantil',
  'cadmium': 'Sin función nutricional; se acumula y daña riñón y hueso',
  'inorganicArsenic':
      'Sin función nutricional; cancerígeno, cuanto menos mejor',
  'lead':
      'Sin función nutricional; sin umbral seguro, daña nervios, riñón y presión',
  'acrylamide':
      'Sin función nutricional; se forma en almidones a alta temperatura',
  'pah': 'Sin función nutricional; contaminante cancerígeno de humo y parrilla',
  'nitrite':
      'Aditivo conservante y de color; el exceso causa metahemoglobinemia',
  'sulfite':
      'Aditivo conservante/antioxidante; las personas con asma reaccionan fácil',
};

const Map<String, String> _nutrientDetailEn = {
  'energy':
      'Function: EFSA expresses energy need as average requirement, varying with age, sex, body size and activity; energy comes from carbohydrate, fat, protein, alcohol etc.\nNot meeting: long-term intake below expenditure causes weight loss; EFSA states no single deficiency disease for energy.\nExcess: EFSA set no UL for energy; long-term intake above expenditure is linked to weight gain.\nTypical sources: all foods and energy-containing drinks\nCaution: label energy is an estimate; read it with activity level\nSource: EFSA DRV',
  'protein':
      'Function: protein supplies amino acids to maintain, repair and build tissue and functional molecules; EFSA adult PRI is 0.83 g/kg body weight/day.\nNot meeting: long-term shortfall cannot meet nitrogen balance and tissue maintenance; EFSA average requirement is 0.66 g/kg/day.\nExcess: EFSA set no protein UL; intakes up to twice the PRI in adults are considered safe.\nTypical sources: meat, fish, eggs, dairy, legumes, grains\nCaution: general references do not apply in conditions such as kidney disease\nSource: EFSA DRV',
  'carbohydrates':
      'Function: main energy nutrient; glucose fuels brain and other tissues; EFSA adult reference range is 45-60% of total energy.\nNot meeting: very low intake mobilises fat and protein; IOM notes about 50-100 g/day prevents ketosis; EFSA sets no single deficiency disease.\nExcess: EFSA set no carbohydrate UL; harm depends on total energy, sugars and food type.\nTypical sources: grains, potatoes, legumes, fruit, dairy\nCaution: distinguish whole-grain starch from added sugars\nSource: EFSA DRV / IOM DRI',
  'fat':
      'Function: energy, cell membranes and fat-soluble vitamin uptake; essential fatty acids must come from food; EFSA adult range is 20-35% of energy.\nNot meeting: very low total fat can short essential fatty acids and fat-soluble vitamins; EFSA defines no single deficiency disease.\nExcess: EFSA set no total-fat UL; WHO advises no more than 30% of energy to help prevent unhealthy weight gain.\nTypical sources: vegetable oils, nuts, fish, meat, dairy\nCaution: energy-dense; watch total energy\nSource: EFSA DRV / WHO',
  'saturatedFat':
      'Function: saturated fatty acids can be made by the body and are not dietary essentials; EFSA: as low as possible in a nutritionally adequate diet.\nNot meeting: no official requirement; EFSA states it is not essential, no deficiency wording.\nExcess: intake relates dose-wise to higher blood LDL cholesterol; EFSA set no UL; WHO advises no more than 10% of energy (at most 10%, exactly at it is not over).\nTypical sources: butter, fatty meat, cheese, coconut and palm oil\nCaution: often arrives with processed meat and pastries\nSource: EFSA DRV / WHO',
  'transFat':
      'Function: trans fatty acids are not dietary essentials; EFSA set no reference intake and advises as low as possible.\nNot meeting: no official requirement; EFSA states it is not essential, no deficiency wording.\nExcess: higher intake is linked to raised blood cholesterol and heart disease risk; EFSA set no UL; WHO advises below 1% of energy.\nTypical sources: partly hydrogenated oils, fried and baked processed foods\nCaution: check ingredient lists for partly hydrogenated oil\nSource: EFSA DRV / WHO',
  'fibre':
      'Function: supports normal bowel function; EFSA adult AI is 25 g/day; higher intake is linked to lower cardiovascular and type 2 diabetes risk.\nNot meeting: low intake works against normal bowel habit; EFSA sets no single-deficiency floor.\nExcess: EFSA set no fibre UL; no clear official excess-harm wording.\nTypical sources: whole grains, legumes, vegetables, fruit, nuts\nCaution: a sudden large increase can upset the gut\nSource: EFSA DRV',
  'sugars':
      'Function: total sugars cover naturally present plus added/free sugars; EFSA: frequent high-sugar foods raise dental caries risk, sugary drinks link to weight gain.\nNot meeting: no official requirement; sugar is not an essential nutrient.\nExcess: EFSA (2022) found evidence insufficient for a total-sugars UL or safe amount; added and free sugars should be as low as possible.\nTypical sources: fruit, dairy, honey, sweets, sugary drinks\nCaution: total sugars are not added sugars; check the source\nSource: EFSA UL opinion (2022, no UL set)',
  'addedSugars':
      'Function: free sugars include added sugars and sugars in honey, syrups and juices; this row counts the known lower bound only, unknowns and estimates listed separately; EFSA: as low as possible.\nNot meeting: no official requirement; added sugar is not essential.\nExcess: EFSA set no UL or safe amount; evidence links obesity and dyslipidaemia risk; WHO advises free sugars below 10% of energy, below 5% may add benefit.\nTypical sources: sugary drinks, desserts, sweets, sweet sauces\nCaution: sugars in honey and juice count as free sugars\nSource: EFSA UL opinion (2022, no UL set) / WHO',
  'sodium':
      'Function: fluid-volume distribution, solute uptake and membrane potential with potassium; EFSA adult safe and adequate intake is 2.0 g sodium/day.\nNot meeting: EFSA based the safe adequate intake on sodium balance, with no single deficiency disease for the general population.\nExcess: sodium intake is directly linked to raised blood pressure; EFSA set no UL for lack of data; WHO advises salt below 5 g/day (sodium below 2 g/day).\nTypical sources: salt, soy sauce, processed meat, bread, cheese\nCaution: hidden salt sits in processed foods and sauces\nSource: EFSA DRV / WHO',
  'potassium':
      'Function: essential mineral; EFSA adult AI is 3500 mg/day, based on blood-pressure benefit and links between lower intake and higher stroke risk.\nNot meeting: below the AI links to higher blood pressure and stroke risk; EFSA set no average requirement.\nExcess: EFSA set no UL for lack of data; no official food-potassium excess threshold for the general population.\nTypical sources: legumes, potatoes, bananas, vegetables, dairy, fish\nCaution: kidney disease or potassium salt substitutes need medical advice\nSource: EFSA DRV / WHO',
  'calcium':
      'Function: main mineral of bone and teeth; muscle contraction, nerve transmission, clotting; effective reference EFSA adult PRI 950 mg/day (from age 65, IOM older-adult RDA 1200 mg/day); a personal goal such as 1000 mg is reference only, never a second verdict.\nNot meeting: long-term shortfall impairs bone mineralisation and raises osteoporosis risk (IOM wording).\nExcess: EFSA adult UL 2500 mg/day; high supplement intake links to kidney-stone risk (IOM wording).\nTypical sources: dairy, yoghurt, cheese, small fish with bones, fortified foods\nCaution: count supplement doses in the total\nSource: EFSA DRV / EFSA UL',
  'magnesium':
      'Function: cofactor of many enzymes; energy metabolism, muscle and nerve function; EFSA adult AI women 300, men 350 mg/day.\nNot meeting: clear deficiency can show muscle cramps and tremor (IOM wording); dietary deficiency is uncommon.\nExcess: EFSA UL 250 mg/day covers only readily dissociable magnesium salts from supplements, water or added foods, not natural food magnesium; excess causes diarrhoea.\nTypical sources: nuts, legumes, whole grains, leafy greens, seeds\nCaution: impaired kidney function needs medical advice before supplementing\nSource: EFSA DRV / EFSA UL',
  'phosphorus':
      'Function: bone mineralisation, membranes, nucleic acids and ATP; EFSA adult AI 550 mg/day.\nNot meeting: dietary deficiency is rare; no clear official general-population wording; severe shortfall affects bone (IOM wording).\nExcess: EFSA set no UL for lack of data; no official food-phosphorus excess threshold.\nTypical sources: dairy, meat, fish, eggs, legumes, grains\nCaution: processed foods carry phosphate additives; kidney disease needs medical advice\nSource: EFSA DRV (no UL set)',
  'iron':
      'Function: haemoglobin and enzyme component; oxygen transport and energy metabolism; EFSA adult PRI men 11, premenopausal women 16 mg/day.\nNot meeting: iron deficiency causes iron-deficiency anaemia with fatigue and pallor (WHO/IOM wording).\nExcess: EFSA set no UL for lack of data; 2024 adult safe intake level 40 mg/day; above it does not necessarily mean risk.\nTypical sources: red meat, shellfish, legumes, fortified grains, leafy greens\nCaution: plant iron absorbs less well; vitamin C helps uptake\nSource: EFSA DRV / EFSA safe level (2024, no UL set)',
  'zinc':
      'Function: component of many enzymes and proteins; immunity, DNA and protein synthesis, wound healing; EFSA reference varies with phytate intake.\nNot meeting: deficiency can cause growth retardation, impaired immunity and delayed wound healing (IOM wording).\nExcess: EFSA adult UL 25 mg/day; long-term excess interferes with copper uptake and status.\nTypical sources: oysters, meat, shellfish, legumes, nuts, whole grains\nCaution: high-dose supplements can cause copper deficiency\nSource: EFSA DRV / EFSA UL',
  'copper':
      'Function: enzyme cofactor; energy production, connective tissue and iron metabolism; EFSA adult AI women 1.3, men 1.6 mg/day.\nNot meeting: dietary deficiency is rare; can cause anaemia and neutropenia (IOM wording).\nExcess: EFSA adult UL 5 mg/day; excess causes gut upset and liver injury (IOM wording).\nTypical sources: liver, shellfish, nuts, seeds, whole grains, cocoa\nCaution: excess zinc supplements can induce copper deficiency\nSource: EFSA DRV / EFSA UL',
  'manganese':
      'Function: enzyme cofactor; bone formation and carbohydrate/amino-acid metabolism; EFSA adult AI 3 mg/day.\nNot meeting: no clear official dietary-deficiency wording in healthy people; clinical deficiency is very rare.\nExcess: EFSA set no UL for lack of data; 2023 adult safe intake level 8 mg/day; excess is mainly non-dietary, neurotoxicity is the IOM endpoint.\nTypical sources: whole grains, nuts, legumes, tea, leafy greens\nCaution: count supplements and food together\nSource: EFSA DRV / EFSA safe level (2023, no UL set)',
  'molybdenum':
      'Function: cofactor of sulfite oxidase, xanthine oxidase and other enzymes; EFSA adult AI 65 µg/day.\nNot meeting: no clear official dietary-deficiency wording in healthy people; clinical deficiency is very rare.\nExcess: EFSA adult UL 600 µg/day, based on a reproductive-toxicity endpoint (EFSA wording).\nTypical sources: legumes, grains, nuts, liver, dairy\nCaution: ordinary diets sit far below the cap\nSource: EFSA DRV / EFSA UL',
  'iodine':
      'Function: thyroid hormone synthesis, regulating metabolism and growth; EFSA adult AI 150 µg/day.\nNot meeting: deficiency causes goitre and hypothyroidism; severe lack in pregnancy harms fetal neurodevelopment (WHO wording).\nExcess: EFSA adult UL 600 µg/day; excess disturbs thyroid function.\nTypical sources: iodised salt, sea fish, dairy, eggs, seaweed\nCaution: seaweed iodine is very high and variable\nSource: EFSA DRV / EFSA UL',
  'selenium':
      'Function: selenoproteins such as glutathione peroxidase; antioxidant defence and thyroid hormone metabolism; EFSA adult AI 70 µg/day.\nNot meeting: severe deficiency links to Keshan disease (IOM wording); general-population deficiency is uncommon.\nExcess: EFSA 2023 adult UL 255 µg/day; excess causes hair loss and brittle nails (selenosis).\nTypical sources: Brazil nuts, seafood, meat, eggs, grains\nCaution: Brazil nuts are so rich that a little nears the cap\nSource: EFSA DRV / EFSA UL (2023)',
  'fluoride':
      'Function: tooth-enamel mineralisation; EFSA AI about 0.05 mg/kg body weight/day (men 3.4, women 2.9 mg/day) sits above its 2025 safe intake level and evidence has not converged, so this row is managed by the cap, not by chasing the AI.\nNot meeting: no single official deficiency disease for the general population; ordinary diets need no fluoride top-up.\nExcess: EFSA 2025 safe intake level 3.3 mg/day (a safe level, not a UL); long-term excess causes dental and skeletal fluorosis.\nTypical sources: tea, fluoridated drinking water, seafood\nCaution: tea and fluoridated water are the main variables; no need to supplement an ordinary diet\nSource: EFSA safe intake level (2025, not a UL)',
  'chloride':
      'Function: main extracellular anion; fluid and acid-base balance; EFSA adult AI about 3.1 g/day.\nNot meeting: deficiency is rare on ordinary diets; no clear official wording.\nExcess: EFSA set no chloride UL; control it together with sodium, do not chase it alone.\nTypical sources: salt and salted processed foods\nCaution: same source as sodium; limiting salt controls both\nSource: EFSA DRV (no UL set)',
  'chromium':
      'Function: trivalent chromium was once thought to aid glucose metabolism; EFSA assessed it and established neither essentiality nor a reference intake.\nNot meeting: EFSA set no recommended amount and no clear deficiency wording.\nExcess: EFSA set no UL; no need to track it alone, an ordinary diet suffices.\nTypical sources: whole grains, meat, brewer yeast (content varies widely)\nCaution: no need to choose foods or supplements for chromium\nSource: EFSA DRV (no reference value/UL set)',
  'water':
      'Function: temperature regulation, transport and waste excretion; EFSA adult total-water AI women 2.0, men 2.5 L/day, including water in food and drinks.\nNot meeting: too little causes dehydration; EFSA states an AI, no single deficiency threshold.\nExcess: EFSA set no water UL; no clear official general-population excess threshold.\nTypical sources: drinking water, drinks, soups, fruit, vegetables\nCaution: needs rise with heat and exercise\nSource: EFSA DRV (no UL set)',
  'alcohol':
      'Function: not an essential nutrient; about 7 kcal per gram; WHO 2023 statement: no amount of alcohol is safe for health.\nNot meeting: no official requirement; alcohol is not essential.\nExcess: WHO: risk starts from the first drop; alcohol is a group 1 carcinogen causing at least 7 cancers and raising liver, cardiovascular and dependence risk; more drinking, more harm.\nTypical sources: beer, wine, spirits and other alcoholic drinks\nCaution: higher risk in pregnancy, driving and with medication\nSource: WHO (2023)',
  'cholesterol':
      'Function: needed for membranes and hormone synthesis but made by the body, not a dietary essential; EFSA set no reference intake.\nNot meeting: no official requirement; EFSA states it is not essential.\nExcess: dietary cholesterol relates dose-wise to blood LDL cholesterol, but EFSA names saturated fat the main dietary determinant; EFSA set no cholesterol UL or reference value.\nTypical sources: egg yolk, offal, shellfish, meat, dairy\nCaution: watching cholesterol alone misses saturated fat\nSource: EFSA DRV (2010, no reference value/UL set)',
  'vitaminA':
      'Function: EFSA wording: normal vision, immunity and cell differentiation; beta-carotene among carotenoids converts to vitamin A.\nNot meeting: long-term shortfall causes night blindness, dry eye and higher infection risk (WHO/EFSA wording).\nExcess: preformed vitamin A (retinol) EFSA UL adults 3000 µg RE/day; excess injures the liver and raises fetal malformation risk; EFSA set no beta-carotene UL.\nTypical sources: liver, egg yolk, dairy; carrots, sweet potato, dark leafy greens (carotenoids)\nCaution: in pregnancy be careful with liver and high-dose retinol supplements; smokers be careful with large beta-carotene supplements\nSource: EFSA DRV / EFSA UL; WHO',
  'vitaminD':
      'Function: EFSA wording: promotes calcium and phosphorus uptake, maintains normal bone, teeth and muscle function.\nNot meeting: shortfall causes rickets in children, osteomalacia and bone loss in adults.\nExcess: EFSA UL adults 100 µg/day; excess causes hypercalcaemia, hypercalciuria and kidney injury.\nTypical sources: oily fish, egg yolk, fortified dairy; skin synthesis from sunlight\nCaution: supplements plus fortified foods together should not stay above the UL; sunlight does not count as dietary intake\nSource: EFSA DRV / EFSA UL',
  'vitaminE':
      'Function: EFSA wording: vitamin E (alpha-tocopherol) protects cells from oxidative-stress damage.\nNot meeting: deficiency is rare, mostly with fat malabsorption; can damage nerves, muscle and retina.\nExcess: EFSA UL adults 300 mg/day, mainly based on increased bleeding risk.\nTypical sources: vegetable oils, nuts, seeds, dark leafy greens\nCaution: people on anticoagulant/antiplatelet drugs should be careful with large supplement doses\nSource: EFSA DRV / EFSA UL',
  'vitaminK1':
      'Function: EFSA wording: normal blood clotting and bone-protein carboxylation; K1 comes mainly from plants.\nNot meeting: shortfall prolongs clotting time and raises bleeding risk.\nExcess: EFSA set no cap (data insufficient for a UL); unset does not mean any amount is safe.\nTypical sources: dark leafy greens, cruciferous vegetables, vegetable oils\nCaution: people on warfarin-type vitamin K antagonists should keep intake steady and follow medical advice\nSource: EFSA DRV (AI); EFSA UL not set',
  'vitaminC':
      'Function: EFSA wording: collagen formation, immune function and non-haem iron uptake.\nNot meeting: long severe shortfall causes scurvy (bleeding gums, poor wound healing).\nExcess: EFSA set no UL (insufficient data); IOM UL adults 2000 mg/day, a soft cap based on gut upset (diarrhoea, nausea), not an EFSA official cap.\nTypical sources: citrus, kiwi, bell pepper, broccoli, strawberries\nCaution: this row labels the IOM 2 g soft cap; large supplement doses upset the gut\nSource: EFSA DRV; EFSA UL not set; IOM DRI UL 2000 mg',
  'vitaminB1':
      'Function: EFSA wording: thiamine supports normal energy metabolism, nerve and heart function.\nNot meeting: deficiency causes beriberi and Wernicke encephalopathy (nerve and cardiovascular symptoms).\nExcess: EFSA set no cap (data insufficient for a UL); no clear food-source toxicity wording.\nTypical sources: whole grains, pork, legumes, nuts\nCaution: refined-grain diets and heavy drinking need more varied sources\nSource: EFSA DRV; EFSA UL not set; WHO',
  'vitaminB2':
      'Function: EFSA wording: riboflavin supports energy metabolism, red-cell maintenance, iron metabolism, skin and mucosa.\nNot meeting: deficiency causes mouth-corner sores, glossitis and seborrhoeic dermatitis.\nExcess: EFSA set no cap (data insufficient for a UL); unset does not mean any amount is safe.\nTypical sources: dairy, eggs, meat, dark leafy greens\nCaution: riboflavin is light-sensitive; store dairy away from light\nSource: EFSA DRV; EFSA UL not set',
  'niacin':
      'Function: EFSA wording: niacin (nicotinic acid/nicotinamide) via NAD/NADP supports normal energy metabolism and skin/mucosa.\nNot meeting: deficiency causes pellagra (dermatitis, diarrhoea, dementia).\nExcess: EFSA UL nicotinic acid 10 mg/day (flushing), nicotinamide 900 mg/day (adults); IOM UL 35 mg/day counts supplement/fortified sources only.\nTypical sources: meat, fish, whole grains, peanuts; tryptophan converts too\nCaution: distinguish nicotinic acid from nicotinamide; do not self-dose large nicotinic acid\nSource: EFSA DRV / EFSA UL; IOM DRI',
  'pantothenicAcid':
      'Function: EFSA wording: pantothenic acid is part of coenzyme A; normal energy metabolism and steroid-hormone synthesis.\nNot meeting: deficiency is rare and EFSA states no clear deficiency disease; experimental lack shows fatigue and paraesthesia.\nExcess: EFSA set no cap (data insufficient for a UL); unset does not mean any amount is safe.\nTypical sources: meat, eggs, whole grains, legumes (widely distributed)\nCaution: widespread in food; large supplements generally unnecessary\nSource: EFSA DRV (AI); EFSA UL not set',
  'vitaminB6':
      'Function: EFSA wording: amino-acid, glycogen and homocysteine metabolism and neurotransmitter synthesis.\nNot meeting: deficiency causes dermatitis, glossitis and anaemia, severe cases convulsions.\nExcess: EFSA 2023 UL adults 12 mg/day; key effect peripheral neuropathy.\nTypical sources: meat, fish, potatoes, bananas, whole grains\nCaution: stacked supplements easily pass the UL; mind official warning symptoms such as tingling hands and feet\nSource: EFSA DRV / EFSA UL (2023)',
  'biotin':
      'Function: EFSA wording: carboxylase cofactor; macronutrient metabolism and skin/hair maintenance.\nNot meeting: deficiency is rare; dermatitis, hair loss, conjunctivitis.\nExcess: EFSA set no cap (data insufficient for a UL); large doses disturb some laboratory test results.\nTypical sources: egg yolk, liver, nuts, legumes, whole grains\nCaution: tell the lab about large biotin supplements before blood tests\nSource: EFSA DRV (AI); EFSA UL not set',
  'folate':
      'Function: EFSA wording: cell division, red-cell formation and homocysteine metabolism.\nNot meeting: shortfall causes megaloblastic anaemia; early-pregnancy lack raises fetal neural-tube defect risk.\nExcess: EFSA UL synthetic folic acid 1000 µg/day (adults), mainly masking vitamin B12 deficiency anaemia; food folate has no such UL.\nTypical sources: dark leafy greens, legumes, citrus, fortified grains\nCaution: the UL counts supplement/fortified folic acid only; follow official folate advice when planning pregnancy\nSource: EFSA DRV / EFSA UL; WHO',
  'vitaminB12':
      'Function: EFSA wording: red-cell formation, nerve function and homocysteine metabolism.\nNot meeting: deficiency causes megaloblastic anaemia and nerve injury (numbness, cognitive change).\nExcess: EFSA set no cap (no clear adverse effect to base a UL on); unset does not mean any amount is safe.\nTypical sources: meat, fish, eggs, dairy; fortified foods\nCaution: vegan diets and malabsorption need fortified or supplement sources\nSource: EFSA DRV (AI); EFSA UL not set',
  'choline':
      'Function: EFSA wording: membrane structure, lipid transport and acetylcholine synthesis; endogenous synthesis does not cover needs.\nNot meeting: very low intake causes liver dysfunction (fatty liver) and muscle injury (EFSA depletion-study wording).\nExcess: EFSA set no UL; IOM UL adults 3500 mg/day, based on hypotension and fishy body odour.\nTypical sources: eggs, liver, meat, soy, peanuts\nCaution: EFSA AI adults 400 mg/day; large supplements follow the IOM cap label\nSource: EFSA DRV (AI); EFSA UL not set; IOM DRI UL',
  'omega3':
      'Function: EFSA wording: EPA+DHA support normal heart function, DHA is a brain/retina structural component, ALA is an essential fatty acid.\nNot meeting: EFSA states no clear deficiency disease; ALA lack can show essential-fatty-acid skin signs.\nExcess: EFSA set no UL; EFSA considers adult supplemental EPA+DHA up to 5 g/day without safety concern (bleeding etc.).\nTypical sources: oily fish (EPA/DHA); flaxseed, chia, walnuts (ALA)\nCaution: EFSA AI EPA+DHA 250 mg/day, ALA 0.5% of energy; fish also brings methylmercury\nSource: EFSA DRV (AI); EFSA UL not set',
  'caffeine':
      'Function: no nutritional essential role; a central stimulant assessed by EFSA for safety only.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA: habitual intake up to 400 mg/day and single doses up to 200 mg in non-pregnant adults raise no safety concern; pregnancy up to 200 mg/day; excess causes insomnia and palpitations.\nTypical sources: coffee, tea, energy drinks, cola, chocolate\nCaution: evening intake disturbs sleep; children/adolescents reference 3 mg/kg body weight/day\nSource: EFSA safety opinion (2015)',
  'methylmercury':
      'Function: no nutrient role; a contaminant accumulating in fish.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA TWI 1.3 µg/kg body weight/week; key effect developmental neurotoxicity, fetus and children most sensitive.\nTypical sources: large predatory fish (shark, swordfish, tuna etc.)\nCaution: in pregnancy and childhood limit high-mercury fish; choose low-mercury fish for omega-3\nSource: EFSA CONTAM TWI',
  'cadmium':
      'Function: no nutrient role; an environmental contaminant accumulating in kidney.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA TWI 2.5 µg/kg body weight/week; key effect renal tubular dysfunction, also linked to lower bone density.\nTypical sources: grains, potatoes, vegetables; shellfish, offal\nCaution: mainly long-term exposure; vary the diet; smoking is also a major source\nSource: EFSA CONTAM TWI',
  'inorganicArsenic':
      'Function: no nutrient role; a genotoxic carcinogenic contaminant.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA set no safe threshold (MOE approach); long-term exposure links to skin, bladder and lung cancer and skin lesions.\nTypical sources: rice and rice products, drinking water, some seaweed\nCaution: vary staple foods beyond rice; cooking rice in plenty of water lowers content (official exposure advice)\nSource: EFSA CONTAM (2024 update, MOE)',
  'lead':
      'Function: no nutrient role; an environmental contaminant.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA sees no threshold evidence for key effects: child neurodevelopment, adult systolic blood pressure and chronic kidney disease, assessed by BMDL/MOE.\nTypical sources: grains, vegetables, drinking water; environmental dust\nCaution: children and pregnancy most sensitive; keep exposure as low as possible\nSource: EFSA CONTAM (BMDL/MOE)',
  'acrylamide':
      'Function: no nutrient role; a process contaminant formed when starchy food is cooked hot and dry.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA: animal studies show carcinogenicity, human evidence not established; assessed as a genotoxic carcinogen by MOE, exposure should be reduced.\nTypical sources: fries, crisps, coffee, biscuits, toast\nCaution: fry and bake to golden, not browned (official exposure advice)\nSource: EFSA CONTAM (MOE)',
  'pah':
      'Function: no nutrient role; contaminants from incomplete combustion, PAH4 as indicator.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA: PAH are genotoxic and carcinogenic with no safe threshold, assessed by MOE; high-exposure consumers are a potential concern.\nTypical sources: smoked/grilled meat and fish, grains, vegetable oils\nCaution: reduce charring; avoid fat dripping into flames and smoke\nSource: EFSA CONTAM (MOE)',
  'nitrite':
      'Function: no nutrient role; food additive (E249-E250) preserving and colouring, inhibiting botulinum bacteria.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA ADI 0.07 mg/kg body weight/day; key effect methaemoglobinaemia; can also form nitrosamines.\nTypical sources: cured meats (ham, sausage); vegetable nitrate converted in the body\nCaution: processed meat in moderation; infants are more sensitive to methaemoglobinaemia\nSource: EFSA food-additive re-evaluation ADI (2017)',
  'sulfite':
      'Function: no nutrient role; food additive (E220-E228) preservative and antioxidant.\nNot meeting: no nutrient role, no deficiency harm.\nExcess: EFSA in 2022 withdrew the temporary ADI for lack of data, moving to MOE assessment showing concern for high consumers; sensitive people can get bronchospasm.\nTypical sources: wine, dried fruit, pickled foods, processed potato\nCaution: asthma/sulfite-sensitive people check labels (allergen labelling)\nSource: EFSA food-additive re-evaluation (2022, ADI withdrawn/MOE)',
};

const Map<String, String> _nutrientDetailEs = {
  'energy':
      'Función: EFSA expresa la necesidad energética como requerimiento medio, según edad, sexo, tamaño corporal y actividad; la energía viene de carbohidratos, grasa, proteína, alcohol, etc.\nNo alcanzar: una ingesta prolongada bajo el gasto causa pérdida de peso; EFSA no describe una enfermedad carencial única para la energía.\nExceso: EFSA no fijó UL de energía; la ingesta prolongada sobre el gasto se asocia a ganancia de peso.\nFuentes típicas: todos los alimentos y bebidas con energía\nPrecaución: la energía de etiqueta es una estimación; léela con el nivel de actividad\nFuente: EFSA DRV',
  'protein':
      'Función: aporta aminoácidos para mantener, reparar y construir tejidos y moléculas funcionales; PRI adulta EFSA 0,83 g/kg de peso/día.\nNo alcanzar: la falta prolongada no cubre el balance de nitrógeno ni el mantenimiento tisular; requerimiento medio EFSA 0,66 g/kg/día.\nExceso: EFSA no fijó UL de proteína; hasta el doble del PRI en adultos se considera seguro.\nFuentes típicas: carne, pescado, huevos, lácteos, legumbres, cereales\nPrecaución: las referencias generales no aplican en situaciones como enfermedad renal\nFuente: EFSA DRV',
  'carbohydrates':
      'Función: principal nutriente energético; la glucosa alimenta cerebro y otros tejidos; rango de referencia adulto EFSA 45-60% de la energía total.\nNo alcanzar: una ingesta muy baja moviliza grasa y proteína; IOM señala unos 50-100 g/día para prevenir cetosis; EFSA no fija una enfermedad carencial única.\nExceso: EFSA no fijó UL de carbohidratos; el daño depende de la energía total, los azúcares y el tipo de alimento.\nFuentes típicas: cereales, patatas, legumbres, fruta, lácteos\nPrecaución: distingue el almidón integral de los azúcares añadidos\nFuente: EFSA DRV / IOM DRI',
  'fat':
      'Función: energía, membranas celulares y absorción de vitaminas liposolubles; los ácidos grasos esenciales deben venir de la comida; rango adulto EFSA 20-35% de la energía.\nNo alcanzar: una grasa total muy baja puede dejar cortos los ácidos grasos esenciales y las vitaminas liposolubles; EFSA no define una enfermedad carencial única.\nExceso: EFSA no fijó UL de grasa total; OMS aconseja no pasar del 30% de la energía para ayudar a prevenir ganancia de peso no saludable.\nFuentes típicas: aceites vegetales, frutos secos, pescado, carne, lácteos\nPrecaución: muy energética; vigila la energía total\nFuente: EFSA DRV / OMS',
  'saturatedFat':
      'Función: los ácidos grasos saturados los fabrica el cuerpo y no son esenciales en la dieta; EFSA: lo más bajo posible en una dieta nutricionalmente adecuada.\nNo alcanzar: sin requerimiento oficial; EFSA indica que no es esencial, sin descripción de carencia.\nExceso: la ingesta se relaciona por dosis con mayor colesterol LDL en sangre; EFSA no fijó UL; OMS aconseja no pasar del 10% de la energía (máx. 10%, justo en él no es pasarse).\nFuentes típicas: mantequilla, carne grasa, queso, aceite de coco y de palma\nPrecaución: suele llegar con carne procesada y bollería\nFuente: EFSA DRV / OMS',
  'transFat':
      'Función: los ácidos grasos trans no son esenciales; EFSA no fijó ingesta de referencia y aconseja lo más bajo posible.\nNo alcanzar: sin requerimiento oficial; EFSA indica que no es esencial, sin descripción de carencia.\nExceso: una ingesta mayor se asocia a colesterol en sangre elevado y riesgo cardiaco; EFSA no fijó UL; OMS aconseja por debajo del 1% de la energía.\nFuentes típicas: aceites parcialmente hidrogenados, fritos y procesados horneados\nPrecaución: busca aceite parcialmente hidrogenado en los ingredientes\nFuente: EFSA DRV / OMS',
  'fibre':
      'Función: apoya el tránsito intestinal normal; IA adulta EFSA 25 g/día; una ingesta mayor se asocia a menor riesgo cardiovascular y de diabetes tipo 2.\nNo alcanzar: una ingesta baja perjudica el tránsito normal; EFSA no fija un mínimo por enfermedad carencial única.\nExceso: EFSA no fijó UL de fibra; sin descripción oficial clara de daño por exceso.\nFuentes típicas: cereales integrales, legumbres, verduras, fruta, frutos secos\nPrecaución: un aumento grande y brusco puede molestar el intestino\nFuente: EFSA DRV',
  'sugars':
      'Función: el azúcar total cubre el natural más el añadido/libre; EFSA: los alimentos azucarados frecuentes aumentan el riesgo de caries y las bebidas azucaradas se asocian a ganancia de peso.\nNo alcanzar: sin requerimiento oficial; el azúcar no es un nutriente esencial.\nExceso: EFSA (2022) vio evidencia insuficiente para un UL o cantidad segura de azúcar total; añadidos y libres, lo más bajos posible.\nFuentes típicas: fruta, lácteos, miel, dulces, bebidas azucaradas\nPrecaución: azúcar total no es azúcar añadido; mira la fuente\nFuente: dictamen UL EFSA (2022, sin UL)',
  'addedSugars':
      'Función: los azúcares libres incluyen los añadidos y los de miel, jarabes y zumos; esta fila cuenta solo el mínimo conocido, desconocidos y estimaciones aparte; EFSA: lo más bajos posible.\nNo alcanzar: sin requerimiento oficial; el azúcar añadido no es esencial.\nExceso: EFSA no fijó UL ni cantidad segura; la evidencia asocia riesgo de obesidad y dislipidemia; OMS aconseja azúcares libres por debajo del 10% de la energía, por debajo del 5% puede aportar beneficio extra.\nFuentes típicas: bebidas azucaradas, postres, dulces, salsas dulces\nPrecaución: los azúcares de miel y zumo cuentan como libres\nFuente: dictamen UL EFSA (2022, sin UL) / OMS',
  'sodium':
      'Función: distribución del volumen de líquidos, captación de solutos y potencial de membrana con el potasio; ingesta segura y adecuada adulta EFSA 2,0 g de sodio/día.\nNo alcanzar: EFSA basó la ingesta segura adecuada en el balance de sodio, sin enfermedad carencial única para la población general.\nExceso: la ingesta de sodio se asocia directamente a presión arterial elevada; EFSA no fijó UL por falta de datos; OMS aconseja sal por debajo de 5 g/día (sodio por debajo de 2 g/día).\nFuentes típicas: sal, salsa de soja, carne procesada, pan, queso\nPrecaución: la sal oculta está en procesados y salsas\nFuente: EFSA DRV / OMS',
  'potassium':
      'Función: mineral esencial; IA adulta EFSA 3500 mg/día, por el beneficio en presión arterial y la asociación entre menor ingesta y mayor riesgo de ictus.\nNo alcanzar: por debajo de la IA se asocia a mayor presión arterial y riesgo de ictus; EFSA no fijó requerimiento medio.\nExceso: EFSA no fijó UL por falta de datos; sin umbral oficial de exceso de potasio alimentario para la población general.\nFuentes típicas: legumbres, patatas, plátanos, verduras, lácteos, pescado\nPrecaución: enfermedad renal o sustitutos de sal con potasio requieren consejo médico\nFuente: EFSA DRV / OMS',
  'calcium':
      'Función: mineral principal de hueso y dientes; contracción muscular, transmisión nerviosa, coagulación; referencia efectiva PRI adulta EFSA 950 mg/día (desde los 65 años, RDA IOM de mayores 1200 mg/día); una meta personal como 1000 mg es solo referencia, nunca un segundo juicio.\nNo alcanzar: la falta prolongada perjudica la mineralización ósea y aumenta el riesgo de osteoporosis (criterio IOM).\nExceso: UL adulto EFSA 2500 mg/día; la ingesta alta en suplementos se asocia a riesgo de cálculos renales (criterio IOM).\nFuentes típicas: lácteos, yogur, queso, pescado pequeño con espinas, alimentos fortificados\nPrecaución: cuenta las dosis de suplemento en el total\nFuente: EFSA DRV / EFSA UL',
  'magnesium':
      'Función: cofactor de muchas enzimas; metabolismo energético, función muscular y nerviosa; IA adulta EFSA mujeres 300, hombres 350 mg/día.\nNo alcanzar: la carencia clara puede dar calambres y temblor (criterio IOM); la carencia alimentaria es poco común.\nExceso: UL EFSA 250 mg/día solo para sales de magnesio fácilmente disociables de suplementos, agua o alimentos añadidos, no el magnesio natural de la comida; el exceso da diarrea.\nFuentes típicas: frutos secos, legumbres, cereales integrales, hojas verdes, semillas\nPrecaución: función renal alterada requiere consejo médico antes de suplementar\nFuente: EFSA DRV / EFSA UL',
  'phosphorus':
      'Función: mineralización ósea, membranas, ácidos nucleicos y ATP; IA adulta EFSA 550 mg/día.\nNo alcanzar: la carencia alimentaria es rara; sin descripción oficial clara para la población general; la falta grave afecta al hueso (criterio IOM).\nExceso: EFSA no fijó UL por falta de datos; sin umbral oficial de exceso de fósforo alimentario.\nFuentes típicas: lácteos, carne, pescado, huevos, legumbres, cereales\nPrecaución: los procesados llevan fosfatos aditivos; enfermedad renal requiere consejo médico\nFuente: EFSA DRV (sin UL)',
  'iron':
      'Función: componente de hemoglobina y enzimas; transporte de oxígeno y metabolismo energético; PRI adulta EFSA hombres 11, mujeres premenopáusicas 16 mg/día.\nNo alcanzar: la carencia de hierro causa anemia ferropénica con fatiga y palidez (criterio OMS/IOM).\nExceso: EFSA no fijó UL por falta de datos; nivel seguro de ingesta adulto 2024: 40 mg/día; por encima no significa necesariamente riesgo.\nFuentes típicas: carne roja, marisco, legumbres, cereales fortificados, hojas verdes\nPrecaución: el hierro vegetal se absorbe peor; la vitamina C ayuda\nFuente: EFSA DRV / nivel seguro EFSA (2024, sin UL)',
  'zinc':
      'Función: componente de muchas enzimas y proteínas; inmunidad, síntesis de ADN y proteínas, cicatrización; la referencia EFSA varía con la ingesta de fitatos.\nNo alcanzar: la carencia puede dar retraso del crecimiento, inmunidad alterada y cicatrización lenta (criterio IOM).\nExceso: UL adulto EFSA 25 mg/día; el exceso prolongado interfiere con la absorción y el estado del cobre.\nFuentes típicas: ostras, carne, marisco, legumbres, frutos secos, cereales integrales\nPrecaución: suplementos en dosis altas pueden causar carencia de cobre\nFuente: EFSA DRV / EFSA UL',
  'copper':
      'Función: cofactor enzimático; producción de energía, tejido conectivo y metabolismo del hierro; IA adulta EFSA mujeres 1,3, hombres 1,6 mg/día.\nNo alcanzar: la carencia alimentaria es rara; puede dar anemia y neutropenia (criterio IOM).\nExceso: UL adulto EFSA 5 mg/día; el exceso da molestias intestinales y daño hepático (criterio IOM).\nFuentes típicas: hígado, marisco, frutos secos, semillas, cereales integrales, cacao\nPrecaución: el exceso de suplementos de zinc puede inducir carencia de cobre\nFuente: EFSA DRV / EFSA UL',
  'manganese':
      'Función: cofactor enzimático; formación ósea y metabolismo de carbohidratos/aminoácidos; IA adulta EFSA 3 mg/día.\nNo alcanzar: sin descripción oficial clara de carencia alimentaria en personas sanas; la carencia clínica es muy rara.\nExceso: EFSA no fijó UL por falta de datos; nivel seguro de ingesta adulto 2023: 8 mg/día; el exceso es sobre todo no alimentario, la neurotoxicidad es el criterio IOM.\nFuentes típicas: cereales integrales, frutos secos, legumbres, té, hojas verdes\nPrecaución: cuenta suplementos y comida juntos\nFuente: EFSA DRV / nivel seguro EFSA (2023, sin UL)',
  'molybdenum':
      'Función: cofactor de sulfito oxidasa, xantina oxidasa y otras enzimas; IA adulta EFSA 65 µg/día.\nNo alcanzar: sin descripción oficial clara de carencia alimentaria en personas sanas; la carencia clínica es muy rara.\nExceso: UL adulto EFSA 600 µg/día, basado en un criterio de toxicidad reproductiva (criterio EFSA).\nFuentes típicas: legumbres, cereales, frutos secos, hígado, lácteos\nPrecaución: la dieta ordinaria queda muy por debajo del tope\nFuente: EFSA DRV / EFSA UL',
  'iodine':
      'Función: síntesis de hormonas tiroideas, regulación del metabolismo y el crecimiento; IA adulta EFSA 150 µg/día.\nNo alcanzar: la carencia da bocio e hipotiroidismo; la falta grave en embarazo daña el neurodesarrollo fetal (criterio OMS).\nExceso: UL adulto EFSA 600 µg/día; el exceso altera la función tiroidea.\nFuentes típicas: sal yodada, pescado de mar, lácteos, huevos, algas\nPrecaución: el yodo de las algas es muy alto y variable\nFuente: EFSA DRV / EFSA UL',
  'selenium':
      'Función: selenoproteínas como la glutatión peroxidasa; defensa antioxidante y metabolismo de hormonas tiroideas; IA adulta EFSA 70 µg/día.\nNo alcanzar: la carencia grave se asocia a la enfermedad de Keshan (criterio IOM); en la población general es poco común.\nExceso: UL adulto EFSA 2023: 255 µg/día; el exceso da caída del cabello y uñas quebradizas (selenosis).\nFuentes típicas: nuez de Brasil, marisco, carne, huevos, cereales\nPrecaución: la nuez de Brasil es tan rica que poco ya acerca al tope\nFuente: EFSA DRV / EFSA UL (2023)',
  'fluoride':
      'Función: mineralización del esmalte dental; IA EFSA aprox. 0,05 mg/kg de peso/día (hombres 3,4, mujeres 2,9 mg/día), por encima de su nivel seguro de ingesta 2025 y con evidencia sin converger, así que esta fila se gestiona por el tope, no persiguiendo la IA.\nNo alcanzar: sin enfermedad carencial única oficial para la población general; la dieta ordinaria no necesita aporte extra de flúor.\nExceso: nivel seguro de ingesta EFSA 2025: 3,3 mg/día (nivel seguro, no UL); el exceso prolongado causa fluorosis dental y esquelética.\nFuentes típicas: té, agua potable fluorada, marisco\nPrecaución: té y agua fluorada son las variables principales; no hace falta suplementar una dieta ordinaria\nFuente: nivel seguro de ingesta EFSA (2025, no UL)',
  'chloride':
      'Función: principal anión extracelular; equilibrio de líquidos y ácido-base; IA adulta EFSA aprox. 3,1 g/día.\nNo alcanzar: la carencia es rara con dieta ordinaria; sin descripción oficial clara.\nExceso: EFSA no fijó UL de cloruro; contrólalo junto con el sodio, no lo persigas solo.\nFuentes típicas: sal y procesados salados\nPrecaución: misma fuente que el sodio; limitar la sal controla ambos\nFuente: EFSA DRV (sin UL)',
  'chromium':
      'Función: el cromo trivalente se creyó ayuda del metabolismo de la glucosa; EFSA lo evaluó y no estableció ni esencialidad ni ingesta de referencia.\nNo alcanzar: EFSA no fijó cantidad recomendada ni descripción clara de carencia.\nExceso: EFSA no fijó UL; no hace falta vigilarlo solo, una dieta ordinaria basta.\nFuentes típicas: cereales integrales, carne, levadura de cerveza (contenido muy variable)\nPrecaución: no hace falta elegir alimentos ni suplementos por el cromo\nFuente: EFSA DRV (sin referencia/UL)',
  'water':
      'Función: regulación de temperatura, transporte y excreción; IA de agua total adulta EFSA mujeres 2,0, hombres 2,5 L/día, incluyendo el agua de alimentos y bebidas.\nNo alcanzar: demasiado poca causa deshidratación; EFSA expresa una IA, sin umbral carencial único.\nExceso: EFSA no fijó UL de agua; sin umbral oficial claro de exceso para la población general.\nFuentes típicas: agua potable, bebidas, sopas, fruta, verduras\nPrecaución: la necesidad sube con calor y ejercicio\nFuente: EFSA DRV (sin UL)',
  'alcohol':
      'Función: no es nutriente esencial; unas 7 kcal por gramo; declaración OMS 2023: ninguna cantidad de alcohol es segura para la salud.\nNo alcanzar: sin requerimiento oficial; el alcohol no es esencial.\nExceso: OMS: el riesgo empieza desde la primera gota; el alcohol es cancerígeno del grupo 1, causa al menos 7 cánceres y aumenta riesgo hepático, cardiovascular y de dependencia; a más bebida, más daño.\nFuentes típicas: cerveza, vino, destilados y otras bebidas alcohólicas\nPrecaución: mayor riesgo en embarazo, conducción y con medicación\nFuente: OMS (2023)',
  'cholesterol':
      'Función: necesario para membranas y síntesis hormonal pero lo fabrica el cuerpo, no es esencial en la dieta; EFSA no fijó ingesta de referencia.\nNo alcanzar: sin requerimiento oficial; EFSA indica que no es esencial.\nExceso: el colesterol alimentario se relaciona por dosis con el LDL en sangre, pero EFSA señala la grasa saturada como principal determinante alimentario; EFSA no fijó UL ni valor de referencia de colesterol.\nFuentes típicas: yema de huevo, vísceras, marisco, carne, lácteos\nPrecaución: mirar solo el colesterol esconde la grasa saturada\nFuente: EFSA DRV (2010, sin referencia/UL)',
  'vitaminA':
      'Función: criterio EFSA: visión normal, inmunidad y diferenciación celular; el betacaroteno entre los carotenoides se convierte en vitamina A.\nNo alcanzar: la falta prolongada causa ceguera nocturna, ojo seco y mayor riesgo de infección (criterio OMS/EFSA).\nExceso: vitamina A preformada (retinol) UL adulto EFSA 3000 µg RE/día; el exceso daña el hígado y aumenta el riesgo de malformación fetal; EFSA no fijó UL de betacaroteno.\nFuentes típicas: hígado, yema, lácteos; zanahoria, boniato, hojas verdes oscuras (carotenoides)\nPrecaución: en embarazo cuidado con hígado y suplementos altos de retinol; fumadores cuidado con suplementos grandes de betacaroteno\nFuente: EFSA DRV / EFSA UL; OMS',
  'vitaminD':
      'Función: criterio EFSA: favorece la absorción de calcio y fósforo, mantiene hueso, dientes y función muscular normales.\nNo alcanzar: la falta causa raquitismo en niños, osteomalacia y pérdida ósea en adultos.\nExceso: UL adulto EFSA 100 µg/día; el exceso causa hipercalcemia, hipercalciuria y daño renal.\nFuentes típicas: pescado azul, yema, lácteos fortificados; síntesis en piel por el sol\nPrecaución: suplementos más fortificados juntos no deben quedar sobre el UL; el sol no cuenta como ingesta alimentaria\nFuente: EFSA DRV / EFSA UL',
  'vitaminE':
      'Función: criterio EFSA: la vitamina E (alfa-tocoferol) protege las células del daño por estrés oxidativo.\nNo alcanzar: la carencia es rara, sobre todo con malabsorción de grasa; puede dañar nervios, músculo y retina.\nExceso: UL adulto EFSA 300 mg/día, basado sobre todo en mayor riesgo de sangrado.\nFuentes típicas: aceites vegetales, frutos secos, semillas, hojas verdes oscuras\nPrecaución: con anticoagulantes/antiagregantes cuidado con dosis grandes de suplemento\nFuente: EFSA DRV / EFSA UL',
  'vitaminK1':
      'Función: criterio EFSA: coagulación normal y carboxilación de proteínas óseas; la K1 viene sobre todo de plantas.\nNo alcanzar: la falta prolonga el tiempo de coagulación y aumenta el riesgo de sangrado.\nExceso: EFSA no fijó tope (datos insuficientes para un UL); sin tope no significa que cualquier cantidad sea segura.\nFuentes típicas: hojas verdes oscuras, crucíferas, aceites vegetales\nPrecaución: con antagonistas de la vitamina K tipo warfarina, ingesta estable y consejo médico\nFuente: EFSA DRV (IA); UL EFSA sin fijar',
  'vitaminC':
      'Función: criterio EFSA: formación de colágeno, función inmune y absorción de hierro no hemo.\nNo alcanzar: la falta grave prolongada causa escorbuto (encías que sangran, mala cicatrización).\nExceso: EFSA no fijó UL (datos insuficientes); UL adulto IOM 2000 mg/día, tope blando por molestias intestinales (diarrea, náuseas), no un tope oficial EFSA.\nFuentes típicas: cítricos, kiwi, pimiento, brócoli, fresas\nPrecaución: esta fila etiqueta el tope blando IOM de 2 g; dosis grandes de suplemento molestan el intestino\nFuente: EFSA DRV; UL EFSA sin fijar; UL IOM DRI 2000 mg',
  'vitaminB1':
      'Función: criterio EFSA: la tiamina apoya el metabolismo energético normal y la función nerviosa y cardiaca.\nNo alcanzar: la carencia causa beriberi y encefalopatía de Wernicke (síntomas nerviosos y cardiovasculares).\nExceso: EFSA no fijó tope (datos insuficientes para un UL); sin descripción clara de toxicidad alimentaria.\nFuentes típicas: cereales integrales, cerdo, legumbres, frutos secos\nPrecaución: dietas de cereales refinados y bebida abundante necesitan fuentes más variadas\nFuente: EFSA DRV; UL EFSA sin fijar; OMS',
  'vitaminB2':
      'Función: criterio EFSA: la riboflavina apoya el metabolismo energético, el mantenimiento de glóbulos rojos, el metabolismo del hierro, piel y mucosas.\nNo alcanzar: la carencia causa boqueras, glositis y dermatitis seborreica.\nExceso: EFSA no fijó tope (datos insuficientes para un UL); sin tope no significa que cualquier cantidad sea segura.\nFuentes típicas: lácteos, huevos, carne, hojas verdes oscuras\nPrecaución: la riboflavina es sensible a la luz; guarda los lácteos lejos de la luz\nFuente: EFSA DRV; UL EFSA sin fijar',
  'niacin':
      'Función: criterio EFSA: la niacina (ácido nicotínico/nicotinamida) vía NAD/NADP apoya el metabolismo energético normal y piel/mucosas.\nNo alcanzar: la carencia causa pelagra (dermatitis, diarrea, demencia).\nExceso: UL EFSA ácido nicotínico 10 mg/día (rubor), nicotinamida 900 mg/día (adultos); UL IOM 35 mg/día cuenta solo fuentes de suplemento/fortificadas.\nFuentes típicas: carne, pescado, cereales integrales, cacahuete; el triptófano también se convierte\nPrecaución: distingue ácido nicotínico de nicotinamida; no te automediques dosis grandes de ácido nicotínico\nFuente: EFSA DRV / EFSA UL; IOM DRI',
  'pantothenicAcid':
      'Función: criterio EFSA: el ácido pantoténico forma parte de la coenzima A; metabolismo energético normal y síntesis de hormonas esteroideas.\nNo alcanzar: la carencia es rara y EFSA no describe una enfermedad carencial clara; la falta experimental da fatiga y parestesias.\nExceso: EFSA no fijó tope (datos insuficientes para un UL); sin tope no significa que cualquier cantidad sea segura.\nFuentes típicas: carne, huevos, cereales integrales, legumbres (muy distribuido)\nPrecaución: muy extendido en la comida; suplementos grandes generalmente innecesarios\nFuente: EFSA DRV (IA); UL EFSA sin fijar',
  'vitaminB6':
      'Función: criterio EFSA: metabolismo de aminoácidos, glucógeno y homocisteína y síntesis de neurotransmisores.\nNo alcanzar: la carencia causa dermatitis, glositis y anemia, en casos graves convulsiones.\nExceso: UL adulto EFSA 2023: 12 mg/día; efecto clave neuropatía periférica.\nFuentes típicas: carne, pescado, patatas, plátanos, cereales integrales\nPrecaución: suplementos sumados pasan fácil el UL; atiende a síntomas oficiales de aviso como hormigueo en manos y pies\nFuente: EFSA DRV / EFSA UL (2023)',
  'biotin':
      'Función: criterio EFSA: cofactor de carboxilasas; metabolismo de macronutrientes y mantenimiento de piel y cabello.\nNo alcanzar: la carencia es rara; dermatitis, caída del cabello, conjuntivitis.\nExceso: EFSA no fijó tope (datos insuficientes para un UL); dosis grandes alteran algunos resultados de laboratorio.\nFuentes típicas: yema, hígado, frutos secos, legumbres, cereales integrales\nPrecaución: avisa de suplementos grandes de biotina antes de análisis de sangre\nFuente: EFSA DRV (IA); UL EFSA sin fijar',
  'folate':
      'Función: criterio EFSA: división celular, formación de glóbulos rojos y metabolismo de la homocisteína.\nNo alcanzar: la falta causa anemia megaloblástica; al inicio del embarazo aumenta el riesgo de defectos del tubo neural fetal.\nExceso: UL EFSA ácido fólico sintético 1000 µg/día (adultos), sobre todo por enmascarar la anemia por carencia de vitamina B12; el folato alimentario no tiene ese UL.\nFuentes típicas: hojas verdes oscuras, legumbres, cítricos, cereales fortificados\nPrecaución: el UL cuenta solo ácido fólico de suplemento/fortificado; sigue el consejo oficial de folato al planear un embarazo\nFuente: EFSA DRV / EFSA UL; OMS',
  'vitaminB12':
      'Función: criterio EFSA: formación de glóbulos rojos, función nerviosa y metabolismo de la homocisteína.\nNo alcanzar: la carencia causa anemia megaloblástica y daño nervioso (entumecimiento, cambios cognitivos).\nExceso: EFSA no fijó tope (sin efecto adverso claro para basar un UL); sin tope no significa que cualquier cantidad sea segura.\nFuentes típicas: carne, pescado, huevos, lácteos; alimentos fortificados\nPrecaución: dietas veganas y malabsorción necesitan fuentes fortificadas o suplemento\nFuente: EFSA DRV (IA); UL EFSA sin fijar',
  'choline':
      'Función: criterio EFSA: estructura de membranas, transporte de lípidos y síntesis de acetilcolina; la síntesis propia no cubre las necesidades.\nNo alcanzar: una ingesta muy baja causa disfunción hepática (hígado graso) y daño muscular (criterio de estudios de depleción EFSA).\nExceso: EFSA no fijó UL; UL adulto IOM 3500 mg/día, por hipotensión y olor corporal a pescado.\nFuentes típicas: huevos, hígado, carne, soja, cacahuete\nPrecaución: IA adulta EFSA 400 mg/día; suplementos grandes siguen la etiqueta del tope IOM\nFuente: EFSA DRV (IA); UL EFSA sin fijar; UL IOM DRI',
  'omega3':
      'Función: criterio EFSA: EPA+DHA apoyan la función cardiaca normal, el DHA es componente estructural de cerebro/retina, el ALA es un ácido graso esencial.\nNo alcanzar: EFSA no describe una enfermedad carencial clara; la falta de ALA puede dar signos cutáneos de carencia de ácidos grasos esenciales.\nExceso: EFSA no fijó UL; EFSA considera el EPA+DHA suplementario adulto hasta 5 g/día sin preocupación de seguridad (sangrado, etc.).\nFuentes típicas: pescado azul (EPA/DHA); linaza, chía, nueces (ALA)\nPrecaución: IA EFSA EPA+DHA 250 mg/día, ALA 0,5% de la energía; el pescado también trae metilmercurio\nFuente: EFSA DRV (IA); UL EFSA sin fijar',
  'caffeine':
      'Función: sin papel nutricional esencial; estimulante central evaluado por EFSA solo en seguridad.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: EFSA: ingesta habitual hasta 400 mg/día y dosis únicas hasta 200 mg en adultos no embarazadas sin preocupación de seguridad; embarazo hasta 200 mg/día; el exceso causa insomnio y palpitaciones.\nFuentes típicas: café, té, bebidas energéticas, cola, chocolate\nPrecaución: tomarla por la noche altera el sueño; referencia niños/adolescentes 3 mg/kg de peso/día\nFuente: dictamen de seguridad EFSA (2015)',
  'methylmercury':
      'Función: sin papel nutricional; contaminante que se acumula en el pescado.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: IST EFSA 1,3 µg/kg de peso/semana; efecto clave neurotoxicidad del desarrollo, feto y niños más sensibles.\nFuentes típicas: pescado depredador grande (tiburón, pez espada, atún, etc.)\nPrecaución: en embarazo e infancia limita el pescado alto en mercurio; elige pescado bajo en mercurio para el omega-3\nFuente: EFSA CONTAM IST',
  'cadmium':
      'Función: sin papel nutricional; contaminante ambiental que se acumula en el riñón.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: IST EFSA 2,5 µg/kg de peso/semana; efecto clave disfunción tubular renal, también asociado a menor densidad ósea.\nFuentes típicas: cereales, patatas, verduras; marisco, vísceras\nPrecaución: sobre todo exposición prolongada; varía la dieta; fumar también es fuente importante\nFuente: EFSA CONTAM IST',
  'inorganicArsenic':
      'Función: sin papel nutricional; contaminante cancerígeno genotóxico.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: EFSA no fijó umbral seguro (enfoque MOE); la exposición prolongada se asocia a cáncer de piel, vejiga y pulmón y lesiones cutáneas.\nFuentes típicas: arroz y productos de arroz, agua potable, algunas algas\nPrecaución: varía los alimentos base más allá del arroz; cocer el arroz en mucha agua baja el contenido (consejo oficial de exposición)\nFuente: EFSA CONTAM (actualización 2024, MOE)',
  'lead':
      'Función: sin papel nutricional; contaminante ambiental.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: EFSA no ve evidencia de umbral para efectos clave: neurodesarrollo infantil, presión sistólica adulta y enfermedad renal crónica, evaluados por BMDL/MOE.\nFuentes típicas: cereales, verduras, agua potable; polvo ambiental\nPrecaución: niños y embarazo más sensibles; exposición lo más baja posible\nFuente: EFSA CONTAM (BMDL/MOE)',
  'acrylamide':
      'Función: sin papel nutricional; contaminante de proceso que se forma al cocinar almidones caliente y seco.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: EFSA: estudios animales muestran carcinogenicidad, evidencia humana no establecida; evaluada como cancerígeno genotóxico por MOE, conviene reducir la exposición.\nFuentes típicas: patatas fritas, chips, café, galletas, tostadas\nPrecaución: fríe y hornea hasta dorado, no tostado oscuro (consejo oficial de exposición)\nFuente: EFSA CONTAM (MOE)',
  'pah':
      'Función: sin papel nutricional; contaminantes de combustión incompleta, HAP4 como indicador.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: EFSA: los HAP son genotóxicos y cancerígenos sin umbral seguro, evaluados por MOE; los consumidores de alta exposición son una preocupación potencial.\nFuentes típicas: carne y pescado ahumados/a la parrilla, cereales, aceites vegetales\nPrecaución: reduce lo quemado; evita que la grasa gotee a la llama y humee\nFuente: EFSA CONTAM (MOE)',
  'nitrite':
      'Función: sin papel nutricional; aditivo alimentario (E249-E250) conservante y de color, inhibe la bacteria del botulismo.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: IDA EFSA 0,07 mg/kg de peso/día; efecto clave metahemoglobinemia; también puede formar nitrosaminas.\nFuentes típicas: carnes curadas (jamón, salchicha); nitrato vegetal convertido en el cuerpo\nPrecaución: carne procesada con moderación; los lactantes son más sensibles a la metahemoglobinemia\nFuente: reevaluación de aditivos EFSA IDA (2017)',
  'sulfite':
      'Función: sin papel nutricional; aditivo alimentario (E220-E228) conservante y antioxidante.\nNo alcanzar: sin papel nutricional, sin daño por carencia.\nExceso: EFSA en 2022 retiró la IDA temporal por falta de datos, pasando a evaluación MOE con preocupación para consumidores altos; las personas sensibles pueden tener broncoespasmo.\nFuentes típicas: vino, fruta desecada, encurtidos, patata procesada\nPrecaución: asma/sensibilidad a sulfitos: mira las etiquetas (etiquetado de alérgenos)\nFuente: reevaluación de aditivos EFSA (2022, IDA retirada/MOE)',
};
