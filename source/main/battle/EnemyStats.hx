package main.battle;

typedef EnemyStats =
{
    var health:Int;
    var attack:Int;
    var defense:Int;
    var speed:Int;
    @:optional var experience:Int;
    @:optional var sparePercentage:Float;
    @:optional var initialSparePercentage:Float;
}

typedef EnemyActs =
{
    var spare:String;
    var attack:String;
    var defend:String;
    var item:String;
}

typedef EnemyCheck =
{
    var first:String;
}

typedef EnemyData =
{
    var name:String;
    var type:String;
    var introText:String;
    var stats:EnemyStats;
    @:optional var check_text:EnemyCheck;
    @:optional var acts:Dynamic;
    @:optional var attacks:Array<Dynamic>;
    @:optional var dialogues:Array<Dynamic>;
    @:optional var turnTexts:Array<String>;
}