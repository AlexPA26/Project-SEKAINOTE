package main.battle;

class BattleTurnLogic
{
    public var playerTurn:String;
    public var numTurn:Int = 1;

    public function new()
    {
        setTurn(1);
    }

    public function setTurn(player:Int):Void
    {
        numTurn = player;
        switch (player)
        {
            case 1: playerTurn = "kris";
            case 2: playerTurn = "susie";
            case 3: playerTurn = "ralsei"; 
            default: playerTurn = "kris";
        }
    }
}