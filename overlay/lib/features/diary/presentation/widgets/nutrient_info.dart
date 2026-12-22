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
  'energy': NutrientInfo(headline: '供身体活动与代谢；长期过剩可增重', function: 'EFSA以平均需要量表示能量需要，依年龄、性别、体型与身体活动水平而异。能量来自碳水化合物、脂肪、蛋白质、酒精等。', deficiency: '长期摄入低于消耗可致体重下降；EFSA未以单一缺乏症表述能量不足。', excess: 'EFSA未设能量可耐受最高摄入量（UL）；长期摄入高于消耗与体重增加相关。', sources: '各类食物与含能量饮料', caution: '标签能量为估算值，需结合活动量理解', reference: 'EFSA DRV'),
  'protein': NutrientInfo(headline: '构成组织与酶；成人参考0.83克/公斤', function: '蛋白质提供氨基酸，用于维持、修复与合成身体组织及多种功能分子。EFSA成人人群参考摄入量为0.83克/公斤体重/日。', deficiency: '长期摄入不足不能满足氮平衡与组织维持需要；EFSA以平均需要量0.66克/公斤体重/日为评估基础。', excess: 'EFSA未设蛋白质UL；其意见认为成人摄入达参考量两倍被视为安全。', sources: '肉、鱼、蛋、奶、豆类、谷物', caution: '肾病等特殊情况不适用一般参考值', reference: 'EFSA DRV'),
  'carbohydrates': NutrientInfo(headline: '主要能量来源；参考占能量45–60%', function: '碳水化合物是主要供能营养素，葡萄糖为脑等组织的重要燃料。EFSA成人参考摄入范围为总能量的45–60%。', deficiency: '摄入过低时身体可动员脂肪与蛋白质供能；IOM指出约50–100克/日可预防酮症，EFSA未设单一缺乏症。', excess: 'EFSA未设碳水化合物UL；过量危害取决于总能量、糖与食物类型，不能一概而论。', sources: '谷物、薯类、豆类、水果、奶', caution: '区分全谷物淀粉与添加糖来源', reference: 'EFSA DRV / IOM DRI'),
  'fat': NutrientInfo(headline: '供能并助脂溶性维生素吸收；占20–35%', function: '脂肪供能、构成细胞膜，并参与脂溶性维生素吸收；必需脂肪酸须由饮食提供。EFSA成人总脂肪参考范围为总能量的20–35%。', deficiency: '总脂肪过低可使必需脂肪酸与脂溶性维生素摄入不足；EFSA未以单一缺乏症定义总脂肪不足。', excess: 'EFSA未设总脂肪UL；WHO建议总脂肪不超过总能量30%以帮助预防不健康增重。', sources: '植物油、坚果、鱼、肉、奶制品', caution: '脂肪能量密度高，注意总能量', reference: 'EFSA DRV / WHO'),
  'saturatedFat': NutrientInfo(headline: '非必需脂肪；应尽可能低，护血脂', function: '饱和脂肪酸可由身体合成，饮食中并非必需。EFSA认为在营养充足饮食中应尽可能低。', deficiency: '官方未设需要量：EFSA明确其非饮食必需，无缺乏表述。', excess: '摄入与血LDL胆固醇升高呈剂量关系；EFSA未设UL，WHO建议低于总能量10%。', sources: '黄油、肥肉、奶酪、椰子油、棕榈油', caution: '常与加工肉、糕点同时出现', reference: 'EFSA DRV / WHO'),
  'transFat': NutrientInfo(headline: '非必需脂肪；应尽可能低，护心血管', function: '反式脂肪酸并非饮食必需，EFSA未设参考摄入量，并认为应尽可能低。', deficiency: '官方未设需要量：EFSA明确其非饮食必需，无缺乏表述。', excess: '较高摄入与血胆固醇升高及心脏病风险相关；EFSA未设UL，WHO建议低于总能量1%。', sources: '部分氢化油、油炸与烘焙加工食品', caution: '查看配料表中的部分氢化油', reference: 'EFSA DRV / WHO'),
  'fibre': NutrientInfo(headline: '助正常排便；成人适宜量25克/日', function: '膳食纤维有助于正常肠道功能，EFSA成人适宜摄入量为25克/日；较高摄入与较低心血管病、2型糖尿病风险相关。', deficiency: '摄入不足可不利于正常排便；EFSA未设以单一缺乏症定义的下限。', excess: 'EFSA未设膳食纤维UL；官方无明确过量危害表述。', sources: '全谷物、豆类、蔬菜、水果、坚果', caution: '突然大幅增加可致胃肠不适', reference: 'EFSA DRV'),
  'sugars': NutrientInfo(headline: '总糖含天然糖；频繁高糖伤牙', function: '总糖包括食物中天然存在的糖与添加/游离糖。EFSA指出频繁摄入高糖食物增加龋齿风险，含糖饮料与增重相关。', deficiency: '官方未设需要量：糖非必需营养素，无缺乏表述。', excess: 'EFSA2022年认为证据不足以设总糖UL或安全量；添加与游离糖应尽可能低。', sources: '水果、奶、蜂蜜、甜食、含糖饮料', caution: '总糖不等于添加糖，需看来源', reference: 'EFSA UL意见（2022，未设UL）'),
  'addedSugars': NutrientInfo(headline: '添加糖应尽可能低；无安全上限', function: '添加糖为加工、烹调或食用时加入的糖，属于游离糖的一部分。EFSA认为在营养充足饮食中应尽可能低。', deficiency: '官方未设需要量：添加糖非必需营养素，无缺乏表述。', excess: 'EFSA未设UL或安全量，证据关联肥胖、血脂异常等风险；WHO建议游离糖低于总能量10%，低于5%可能有额外益处。', sources: '含糖饮料、甜点、糖果、甜味酱料', caution: '蜂蜜、果汁中糖计入游离糖', reference: 'EFSA UL意见（2022，未设UL）/ WHO'),
  'sodium': NutrientInfo(headline: '维持体液与神经功能；盐须限量', function: '钠参与体液容量分布、细胞溶质摄取及与钾共同形成膜电位。EFSA成人安全适宜摄入量为2.0克钠/日。', deficiency: 'EFSA以维持钠平衡为依据设安全适宜量，未以单一缺乏症表述一般人群钠不足。', excess: '钠摄入与血压升高直接相关；EFSA因数据不足未设UL，WHO建议盐低于5克/日（钠低于2克/日）。', sources: '食盐、酱油、加工肉、面包、奶酪', caution: '隐形盐常在加工食品与酱料中', reference: 'EFSA DRV / WHO'),
  'potassium': NutrientInfo(headline: '助血压与神经肌肉；适宜量3.5克', function: '钾为必需矿物质，EFSA成人适宜摄入量为3500毫克/日，依据其对血压的有益作用及较低摄入与较高卒中风险的关联。', deficiency: '低于适宜量与较高血压、卒中风险相关；EFSA未确定平均需要量。', excess: 'EFSA因数据不足未设UL；官方未给出一般人群食物钾过量阈值。', sources: '豆类、土豆、香蕉、蔬菜、奶、鱼', caution: '肾病或用钾盐替代品者需遵医嘱', reference: 'EFSA DRV / WHO'),
  'calcium': NutrientInfo(headline: '构成骨牙并助肌肉神经；防骨量流失', function: '钙是骨骼与牙齿矿化的主要成分，也参与肌肉收缩、神经传导与凝血。EFSA成人参考摄入量约950–1000毫克/日。', deficiency: '长期摄入不足可损害骨矿化并增加骨质疏松风险（IOM口径）。', excess: 'EFSA成人UL为2500毫克/日；过高补充摄入与肾结石等风险相关（IOM口径）。', sources: '奶、酸奶、奶酪、带骨小鱼、钙强化食品', caution: '补充剂剂量应计入总摄入', reference: 'EFSA DRV / EFSA UL'),
  'magnesium': NutrientInfo(headline: '参与酶反应与肌肉神经；防不足', function: '镁是多种酶的辅因子，参与能量代谢、肌肉与神经功能。EFSA成人适宜摄入量为女性300、男性350毫克/日。', deficiency: '明显缺乏可出现肌肉痉挛、震颤等表现（IOM口径）；一般饮食缺乏较少见。', excess: 'EFSA UL为250毫克/日，仅适用于补充剂、水或添加食品中的易解离镁盐，不含食物天然镁；过量可致腹泻。', sources: '坚果、豆类、全谷物、绿叶菜、种子', caution: '肾功能不全者补充镁需遵医嘱', reference: 'EFSA DRV / EFSA UL'),
  'phosphorus': NutrientInfo(headline: '构成骨、细胞与ATP；通常不缺', function: '磷参与骨矿化、细胞膜、核酸与ATP等含磷化合物。EFSA成人适宜摄入量为550毫克/日。', deficiency: '饮食性缺乏罕见；官方无明确的一般人群缺乏表述，严重不足可影响骨骼（IOM口径）。', excess: 'EFSA因数据不足未设UL；官方未给出一般人群食物磷过量阈值。', sources: '奶、肉、鱼、蛋、豆类、谷物', caution: '加工食品含磷添加剂，肾病者需遵医嘱', reference: 'EFSA DRV（未设UL）'),
  'iron': NutrientInfo(headline: '构成血红蛋白运氧；不足可贫血', function: '铁是血红蛋白与多种酶的成分，参与氧运输与能量代谢。EFSA成人参考摄入量为男性11、绝经前女性16毫克/日。', deficiency: '铁缺乏可致缺铁性贫血，表现为疲劳、面色苍白等（WHO/IOM口径）。', excess: 'EFSA因数据不足未设UL，2024年设成人安全摄入水平40毫克/日；高于此值不必然意味着有风险。', sources: '红肉、贝类、豆类、强化谷物、绿叶菜', caution: '植物铁吸收率较低，维C可促进吸收', reference: 'EFSA DRV / EFSA安全水平（2024，未设UL）'),
  'zinc': NutrientInfo(headline: '参与酶、免疫与组织合成；防不足', function: '锌是多种酶与蛋白质的成分，参与免疫、DNA与蛋白质合成及伤口愈合。EFSA参考量依植酸摄入而异。', deficiency: '缺乏可致生长迟缓、免疫功能受损、伤口愈合延迟等（IOM口径）。', excess: 'EFSA成人UL为25毫克/日；长期过量可干扰铜吸收并降低铜状态。', sources: '牡蛎、肉、贝类、豆类、坚果、全谷物', caution: '高剂量补充剂可致铜缺乏', reference: 'EFSA DRV / EFSA UL'),
  'copper': NutrientInfo(headline: '参与酶与铁代谢；过量伤肝', function: '铜是多种酶的辅因子，参与能量产生、结缔组织形成与铁代谢。EFSA成人适宜摄入量为女性1.3、男性1.6毫克/日。', deficiency: '饮食性缺乏罕见，可致贫血与中性粒细胞减少等（IOM口径）。', excess: 'EFSA成人UL为5毫克/日；过量可致胃肠不适与肝损伤（IOM口径）。', sources: '肝脏、贝类、坚果、种子、全谷物、可可', caution: '过量锌补充可诱发铜缺乏', reference: 'EFSA DRV / EFSA UL'),
  'manganese': NutrientInfo(headline: '参与酶与骨代谢；缺乏罕见', function: '锰是多种酶的辅因子，参与骨形成与碳水化合物、氨基酸代谢。EFSA成人适宜摄入量为3毫克/日。', deficiency: '健康人群饮食性缺乏无明确官方表述，临床缺乏极罕见。', excess: 'EFSA因数据不足未设UL，2023年设成人安全摄入水平8毫克/日；过量主要见于非饮食暴露，神经毒性为IOM关注终点。', sources: '全谷物、坚果、豆类、茶、绿叶菜', caution: '补充剂与食物总量一并计算', reference: 'EFSA DRV / EFSA安全水平（2023，未设UL）'),
  'molybdenum': NutrientInfo(headline: '多种酶的辅因子；缺乏极罕见', function: '钼是亚硫酸盐氧化酶、黄嘌呤氧化酶等酶的辅因子。EFSA成人适宜摄入量为65微克/日。', deficiency: '健康人群饮食性缺乏无明确官方表述，临床缺乏极罕见。', excess: 'EFSA成人UL为600微克/日；该上限基于生殖毒性终点（EFSA口径）。', sources: '豆类、谷物、坚果、肝脏、奶', caution: '普通饮食通常远低于上限', reference: 'EFSA DRV / EFSA UL'),
  'iodine': NutrientInfo(headline: '合成甲状腺激素；不足可致甲肿', function: '碘用于合成甲状腺激素，调节代谢与生长发育。EFSA成人适宜摄入量为150微克/日。', deficiency: '缺乏可致甲状腺肿、甲状腺功能减退，孕期严重缺乏损害胎儿神经发育（WHO口径）。', excess: 'EFSA成人UL为600微克/日；过量可扰乱甲状腺功能。', sources: '碘盐、海鱼、奶、蛋、海藻', caution: '海藻碘含量极高且波动大', reference: 'EFSA DRV / EFSA UL'),
  'selenium': NutrientInfo(headline: '抗氧化酶与甲状腺功能；勿过量', function: '硒是谷胱甘肽过氧化物酶等硒蛋白的成分，参与抗氧化防御与甲状腺激素代谢。EFSA成人适宜摄入量为70微克/日。', deficiency: '严重缺乏与克山病等相关（IOM口径）；一般人群缺乏较少见。', excess: 'EFSA2023年成人UL为255微克/日；过量可致脱发、指甲脆裂等硒中毒表现。', sources: '巴西坚果、海鲜、肉、蛋、谷物', caution: '巴西坚果硒含量高，少量即达上限附近', reference: 'EFSA DRV / EFSA UL（2023）'),
  'water': NutrientInfo(headline: '维持体液与体温；含食物中水', function: '水参与体温调节、物质运输与废物排出。EFSA成人总水适宜摄入量为女性2.0、男性2.5升/日，含食物与饮料中的水。', deficiency: '摄入不足可致脱水；EFSA以适宜摄入量表述，未设单一缺乏阈值。', excess: 'EFSA未设水UL；官方无明确一般人群过量阈值表述。', sources: '饮用水、饮料、汤、水果、蔬菜', caution: '高温与运动时需要量增加', reference: 'EFSA DRV（未设UL）'),
  'alcohol': NutrientInfo(headline: '无安全饮酒量；越少越安全', function: '酒精非必需营养素，每克提供约7千卡能量。WHO2023年声明：没有不影响健康的安全饮酒量。', deficiency: '官方未设需要量：酒精非必需营养素，无缺乏表述。', excess: 'WHO指出风险自第一滴开始，酒精为1类致癌物，可致至少7种癌症，并增加肝病、心血管病与依赖风险；饮酒越多危害越大。', sources: '啤酒、葡萄酒、烈酒等酒精饮料', caution: '孕期、驾驶与服药时风险更高', reference: 'WHO（2023）'),
  'cholesterol': NutrientInfo(headline: '身体可自制；饱和脂肪影响更大', function: '胆固醇是细胞膜与激素合成所需物质，可由身体合成，饮食中并非必需。EFSA未设其参考摄入量。', deficiency: '官方未设需要量：EFSA明确其非饮食必需，无缺乏表述。', excess: '膳食胆固醇与血LDL胆固醇呈剂量关系，但EFSA指出饱和脂肪是主要饮食决定因素；EFSA未设胆固醇UL或参考值。', sources: '蛋黄、内脏、贝类、肉、奶制品', caution: '只看胆固醇会漏掉饱和脂肪', reference: 'EFSA DRV（2010，未设参考值/UL）'),
  'vitaminA': NutrientInfo(headline: '护眼与免疫；预成型维A过量伤肝、孕期尤慎', function: 'EFSA口径：维生素A参与正常视觉、免疫与细胞分化，类胡萝卜素中β-胡萝卜素可转化为维生素A。', deficiency: '长期不足可致夜盲、干眼及感染风险上升（WHO/EFSA表述）。', excess: '预成型维生素A（视黄醇）EFSA UL为成人3000µg RE/日，过量可致肝损伤并增加胎儿畸形风险；β-胡萝卜素EFSA未设UL。', sources: '肝、蛋黄、奶制品；胡萝卜、红薯、深绿叶菜（含类胡萝卜素）', caution: '孕期慎食肝及高剂量视黄醇补充剂；吸烟者慎用大剂量β-胡萝卜素补充剂。', reference: 'EFSA DRV / EFSA UL；WHO'),
  'vitaminD': NutrientInfo(headline: '助钙吸收护骨骼；过量致高钙血症', function: 'EFSA口径：维生素D促进钙磷吸收，维持正常骨骼、牙齿与肌肉功能。', deficiency: '不足可致儿童佝偻病、成人骨软化及骨量丢失。', excess: 'EFSA UL为成人100µg/日，过量可致高钙血症、高钙尿及肾损害。', sources: '油性鱼、蛋黄、强化奶；皮肤日晒合成', caution: '补充剂与强化食品合计勿长期超UL；日晒不计入膳食量。', reference: 'EFSA DRV / EFSA UL'),
  'vitaminE': NutrientInfo(headline: '抗氧化护细胞；大剂量增出血倾向', function: 'EFSA口径：维生素E（α-生育酚）保护细胞免于氧化应激损伤。', deficiency: '缺乏罕见，多见于脂肪吸收障碍，可致神经肌肉与视网膜损害。', excess: 'EFSA UL为成人300mg/日，主要基于出血风险增加。', sources: '植物油、坚果、种子、深绿叶菜', caution: '抗凝/抗血小板用药者慎用大剂量补充剂。', reference: 'EFSA DRV / EFSA UL'),
  'vitaminK1': NutrientInfo(headline: '助凝血与骨蛋白；抗凝药者量需稳定', function: 'EFSA口径：维生素K参与正常凝血及骨骼蛋白羧化，K1主要来自植物。', deficiency: '不足可致凝血时间延长与出血风险上升。', excess: 'EFSA未设上限（数据不足以定UL），未定不等于任意量安全。', sources: '深绿叶菜、十字花科蔬菜、植物油', caution: '服用华法林等维生素K拮抗剂者应保持摄入稳定并遵医嘱。', reference: 'EFSA DRV（AI）；EFSA UL未设'),
  'vitaminC': NutrientInfo(headline: '助胶原与铁吸收；大剂量易致肠胃不适', function: 'EFSA口径：维生素C参与胶原形成、免疫功能，并促进非血红素铁吸收。', deficiency: '长期严重不足可致坏血病（牙龈出血、伤口愈合差等）。', excess: 'EFSA未设UL（数据不足）；IOM UL为成人2000mg/日，软上限依据为肠胃不适（腹泻、恶心等），非EFSA官方上限。', sources: '柑橘、猕猴桃、甜椒、西兰花、草莓', caution: '本项以IOM 2g为软上限标注；大剂量补充剂易致肠胃不适。', reference: 'EFSA DRV；EFSA UL未设；IOM DRI UL 2000mg'),
  'vitaminB1': NutrientInfo(headline: '助能量代谢与神经；缺乏致脚气病', function: 'EFSA口径：硫胺素参与正常能量代谢、神经与心脏功能。', deficiency: '缺乏可致脚气病及Wernicke脑病（神经与心血管症状）。', excess: 'EFSA未设上限（数据不足以定UL），食物来源未见明确毒性表述。', sources: '全谷物、猪肉、豆类、坚果', caution: '精制谷物为主、饮酒多者更需注意来源多样。', reference: 'EFSA DRV；EFSA UL未设；WHO'),
  'vitaminB2': NutrientInfo(headline: '助能量与铁代谢；缺乏致口角炎', function: 'EFSA口径：核黄素参与能量代谢、红细胞维护及铁代谢，并护皮肤黏膜。', deficiency: '缺乏可致口角炎、舌炎、脂溢性皮炎等。', excess: 'EFSA未设上限（数据不足以定UL），未定不等于任意量安全。', sources: '奶制品、蛋、肉类、深绿叶菜', caution: '核黄素对光敏感，奶类避光保存。', reference: 'EFSA DRV；EFSA UL未设'),
  'niacin': NutrientInfo(headline: '助能量代谢；烟酸大剂量致潮红', function: 'EFSA口径：烟酸（烟酸/烟酰胺）经NAD/NADP参与正常能量代谢与皮肤黏膜维护。', deficiency: '缺乏可致糙皮病（皮炎、腹泻、痴呆）。', excess: 'EFSA UL：烟酸10mg/日（潮红）、烟酰胺900mg/日（成人）；IOM UL 35mg/日仅计补充/强化来源。', sources: '肉类、鱼、全谷物、花生；色氨酸可转化', caution: '区分烟酸与烟酰胺形式；大剂量烟酸勿自行服用。', reference: 'EFSA DRV / EFSA UL；IOM DRI'),
  'pantothenicAcid': NutrientInfo(headline: '助辅酶A与能量代谢；缺乏罕见', function: 'EFSA口径：泛酸为辅酶A组分，参与正常能量代谢与类固醇激素合成。', deficiency: '缺乏罕见，EFSA无明确缺乏病表述；实验性缺乏可见疲劳、感觉异常。', excess: 'EFSA未设上限（数据不足以定UL），未定不等于任意量安全。', sources: '肉类、蛋、全谷物、豆类（分布广泛）', caution: '食物中广泛存在，一般无需大剂量补充。', reference: 'EFSA DRV（AI）；EFSA UL未设'),
  'vitaminB6': NutrientInfo(headline: '助氨基酸代谢；过量致周围神经病变', function: 'EFSA口径：维生素B6参与氨基酸、糖原与同型半胱氨酸代谢及神经递质合成。', deficiency: '缺乏可致皮炎、舌炎、贫血，严重时惊厥。', excess: 'EFSA 2023年UL为成人12mg/日，关键效应为周围神经病变。', sources: '肉类、鱼、土豆、香蕉、全谷物', caution: '补充剂叠加易超UL，留意手足麻木刺痛等官方警示症状。', reference: 'EFSA DRV / EFSA UL（2023）'),
  'biotin': NutrientInfo(headline: '助宏量营养代谢；大剂量干扰化验', function: 'EFSA口径：生物素为羧化酶辅因子，参与宏量营养素代谢并维护皮肤头发。', deficiency: '缺乏罕见，可致皮炎、脱发、结膜炎等。', excess: 'EFSA未设上限（数据不足以定UL）；大剂量可干扰部分实验室检测结果。', sources: '蛋黄、肝、坚果、豆类、全谷物', caution: '抽血化验前告知大剂量生物素补充剂使用。', reference: 'EFSA DRV（AI）；EFSA UL未设'),
  'folate': NutrientInfo(headline: '助细胞分裂；孕早期不足增神经管缺陷', function: 'EFSA口径：叶酸参与细胞分裂、红细胞形成与同型半胱氨酸代谢。', deficiency: '不足可致巨幼细胞贫血，孕早期不足增加胎儿神经管缺陷风险。', excess: 'EFSA UL为合成叶酸1000µg/日（成人），主要为掩盖维生素B12缺乏的贫血表现；食物叶酸无此UL。', sources: '深绿叶菜、豆类、柑橘、强化谷物', caution: 'UL仅计补充/强化叶酸；备孕人群遵官方叶酸建议。', reference: 'EFSA DRV / EFSA UL；WHO'),
  'vitaminB12': NutrientInfo(headline: '助红细胞与神经；素食者易不足', function: 'EFSA口径：维生素B12参与红细胞形成、神经功能与同型半胱氨酸代谢。', deficiency: '缺乏可致巨幼细胞贫血及神经损害（麻木、认知改变）。', excess: 'EFSA未设上限（无明确不良效应定UL），未定不等于任意量安全。', sources: '肉、鱼、蛋、奶制品；强化食品', caution: '纯素饮食及吸收障碍者需留意强化食品/补充来源。', reference: 'EFSA DRV（AI）；EFSA UL未设'),
  'choline': NutrientInfo(headline: '助肝脂代谢与细胞膜；不足伤肝', function: 'EFSA口径：胆碱参与细胞膜结构、脂质转运与乙酰胆碱合成，内源合成不足以覆盖需要。', deficiency: '极低摄入可致肝功能障碍（脂肪肝）与肌肉损伤（EFSA耗竭研究表述）。', excess: 'EFSA未设UL；IOM UL为成人3500mg/日，依据为低血压、鱼腥体味等。', sources: '蛋、肝、肉类、大豆、花生', caution: 'EFSA AI成人400mg/日；大剂量补充剂参照IOM上限标注。', reference: 'EFSA DRV（AI）；EFSA UL未设；IOM DRI UL'),
  'omega3': NutrientInfo(headline: 'EPA/DHA护心脏；大剂量补充慎出血', function: 'EFSA口径：EPA+DHA有助于正常心脏功能，DHA为脑与视网膜结构成分，ALA为必需脂肪酸。', deficiency: 'EFSA无明确缺乏病表述；ALA不足可致皮肤等必需脂肪酸缺乏表现。', excess: 'EFSA未设UL；EFSA认为成人补充EPA+DHA合计至5g/日未见安全担忧（出血等）。', sources: '油性鱼（EPA/DHA）；亚麻籽、奇亚籽、核桃（ALA）', caution: 'EFSA AI：EPA+DHA 250mg/日、ALA占能量0.5%；鱼类兼顾甲基汞。', reference: 'EFSA DRV（AI）；EFSA UL未设'),
  'caffeine': NutrientInfo(headline: '非必需兴奋剂；成人每日400mg内无担忧', function: '无营养必需作用；为中枢兴奋剂，EFSA仅作安全性评估。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA：非孕成人习惯摄入≤400mg/日、单次≤200mg不引安全担忧；孕期≤200mg/日；过量可致失眠、心悸等。', sources: '咖啡、茶、能量饮料、可乐、巧克力', caution: '睡前摄入易扰睡眠；儿童青少年按3mg/kg体重/日参考。', reference: 'EFSA安全性意见（2015）'),
  'methylmercury': NutrientInfo(headline: '无营养作用；伤胎儿与儿童神经发育', function: '无营养作用，为鱼类中累积的污染物。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA TWI为1.3µg/kg体重/周，关键效应为神经发育毒性，胎儿与儿童最敏感。', sources: '大型掠食性鱼（鲨鱼、剑鱼、金枪鱼等）', caution: '孕期与儿童限制高汞鱼，选低汞鱼兼顾Omega-3。', reference: 'EFSA CONTAM TWI'),
  'cadmium': NutrientInfo(headline: '无营养作用；累积伤肾与骨', function: '无营养作用，为环境污染物，在肾脏累积。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA TWI为2.5µg/kg体重/周，关键效应为肾小管功能损害，并关联骨密度降低。', sources: '谷物、土豆、蔬菜；贝类、动物内脏', caution: '长期暴露为主，饮食多样化；吸烟亦为重要来源。', reference: 'EFSA CONTAM TWI'),
  'inorganicArsenic': NutrientInfo(headline: '无营养作用；致癌物越低越好', function: '无营养作用，为基因毒性致癌污染物。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA未设安全阈值（MOE法），长期暴露与皮肤、膀胱、肺癌及皮肤病变关联。', sources: '大米及米制品、饮水、某些海藻', caution: '大米多样化主食、煮饭多水可降含量（官方减暴露建议）。', reference: 'EFSA CONTAM（2024更新，MOE）'),
  'lead': NutrientInfo(headline: '无营养作用；无安全阈值伤神经肾血压', function: '无营养作用，为环境污染物。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA认为关键效应无阈值证据：儿童神经发育、成人收缩压升高与慢性肾病，用BMDL/MOE评估。', sources: '谷物、蔬菜、饮水；环境粉尘', caution: '儿童与孕期最敏感，暴露应尽可能降低。', reference: 'EFSA CONTAM（BMDL/MOE）'),
  'acrylamide': NutrientInfo(headline: '无营养作用；高温淀粉食物中生成', function: '无营养作用，为高温低水分烹调淀粉食物时生成的加工污染物。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA：动物研究示致癌性，人类证据未确立；按基因毒性致癌物以MOE评估，暴露应降低。', sources: '炸薯条、薯片、咖啡、饼干、烤面包', caution: '煎炸烘烤至金黄勿焦褐（官方减暴露建议）。', reference: 'EFSA CONTAM（MOE）'),
  'pah': NutrientInfo(headline: '无营养作用；烟熏烧烤中致癌污染物', function: '无营养作用，为不完全燃烧生成的污染物，以PAH4为指示物。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA：PAH具基因毒性与致癌性，无安全阈值，以MOE评估，高暴露消费者为潜在担忧。', sources: '烟熏/烧烤肉鱼、谷物、植物油', caution: '减少焦糊、避免油脂滴火冒烟。', reference: 'EFSA CONTAM（MOE）'),
  'nitrite': NutrientInfo(headline: '防腐护色添加剂；过量致高铁血红蛋白', function: '无营养作用；作食品添加剂（E249-E250）防腐护色，抑制肉毒杆菌。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA ADI为0.07mg/kg体重/日，关键效应为高铁血红蛋白血症；并可形成亚硝胺。', sources: '腌制肉制品（火腿、香肠）；蔬菜硝酸盐体内转化', caution: '加工肉适量；婴幼儿对高铁血红蛋白更敏感。', reference: 'EFSA食品添加剂再评估 ADI（2017）'),
  'sulfite': NutrientInfo(headline: '防腐抗氧化添加剂；哮喘者易反应', function: '无营养作用；作食品添加剂（E220-E228）防腐抗氧化。', deficiency: '无营养作用，不存在缺乏危害。', excess: 'EFSA 2022年因数据不足撤回临时ADI，改MOE评估并示高消费者有安全担忧；敏感者可致支气管痉挛。', sources: '葡萄酒、干果、腌制食品、加工土豆', caution: '哮喘/亚硫酸盐敏感者看标签（过敏原标注）。', reference: 'EFSA食品添加剂再评估（2022，ADI撤回/MOE）'),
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
    nutrientInfoById[nutrientId] ??
    nutrientInfoById[_infoAliases[nutrientId]];
