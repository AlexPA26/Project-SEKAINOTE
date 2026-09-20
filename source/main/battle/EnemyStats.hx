package main.battle;

typedef EnemyStats =
{
    var health:Int;
    var attack:Int;
    var defense:Int;
    var speed:Int;
    var sparePercentage:Float;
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
    var check_text:EnemyCheck;
    var acts:EnemyActs;
}