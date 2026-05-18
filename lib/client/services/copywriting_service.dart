import '../../shared/models/models.dart';

class CopywritingService {
  Future<Copywriting> generateCopywriting(String topic, CopywritingStyle style) async {
    await Future.delayed(const Duration(seconds: 2));

    String content = '';
    switch (style) {
      case CopywritingStyle.funny:
        content = '''大家好！今天给大家分享一个超级有趣的故事！

话说有一天，小明去超市买东西，结果发现自己居然把手机落在家里了！

没办法，只能硬着头皮用现金结账，结果翻遍全身只找到一块钱...

你们猜后来怎么着？收银员小姐姐居然说："没关系，下次一起付！"

哈哈哈，是不是很搞笑？记得点赞关注哦！''';
        break;
      case CopywritingStyle.emotional:
        content = '''亲爱的朋友们，今天想和大家聊聊关于成长的故事。

每个人的人生都会遇到挫折和困难，但正是这些经历让我们变得更强大。

记得小时候，我总是害怕黑夜，但现在我明白了，黑夜过后就是黎明。

所以，无论你现在遇到什么困难，请相信，光明就在前方！

感谢你们一直以来的陪伴，爱你们！''';
        break;
      case CopywritingStyle.informative:
        content = '''今天给大家分享几个实用的生活小技巧：

1. 洗衣服时加一勺小苏打，可以让衣服更洁白
2. 用牙膏可以去除水龙头上的水垢
3. 香蕉皮可以用来擦拭皮鞋，让皮鞋光亮如新

这些小技巧简单又实用，赶紧试试吧！

如果觉得有用，记得收藏转发哦！''';
        break;
      case CopywritingStyle.science:
        content = '''今天给大家科普一个有趣的科学知识：

你知道为什么天空是蓝色的吗？

这是因为太阳光中的蓝光波长较短，更容易被大气中的分子散射。

这种现象叫做瑞利散射，是英国物理学家瑞利发现的。

是不是很神奇？科学真的很有趣！

关注我，带你了解更多科学知识！''';
        break;
      case CopywritingStyle.marketing:
        content = '''家人们，今天给大家推荐一款超级好用的产品！

这款产品采用最新科技，品质保证，效果显著！

现在购买还有限时优惠，买一送一！

数量有限，先到先得！

赶紧点击下方链接购买吧！''';
        break;
    }

    return Copywriting(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: topic,
      content: content,
      style: style,
      createdAt: DateTime.now(),
    );
  }

  Future<List<Copywriting>> getCopywritings() async {
    await Future.delayed(const Duration(seconds: 1));
    return [];
  }

  Future<void> saveCopywriting(Copywriting copywriting) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<void> deleteCopywriting(String id) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
