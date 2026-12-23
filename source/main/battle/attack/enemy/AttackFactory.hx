package main.battle.attack.enemy;

import flixel.FlxG;
import flixel.FlxSprite;
import main.battle.attack.enemy.attacks.RudinnAttacks.RudinnJewelAttack;
import main.battle.attack.enemy.attacks.RudinnAttacks.RudinnSpadeSwarm;
import main.battle.data.PartyMemberData;

typedef AttackOption =
{
    var id:String;
    var weight:Float;
}


class AttackFactory
{
    public static function create(attackIdOrName:String, arena:FlxSprite, soul:FlxSprite, data:Dynamic, ?target:PartyMemberData):BaseAttackPattern
    {
        var id:String = normalizeId(attackIdOrName);
        trace(id);
        return switch (id)
        {
            
            case "rudinn_jewel": new RudinnJewelAttack(arena, soul, data, target);
            case "rudinn_spade": new RudinnSpadeSwarm(arena, soul, data, target);

            default: new RudinnJewelAttack(arena, soul, data, target);
        }
    }

    public static function createRandomForEnemy(enemyIdOrName:String, arena:FlxSprite, soul:FlxSprite, data:Dynamic, ?target:PartyMemberData):BaseAttackPattern
    {
        var enemyId:String = normalizeId(enemyIdOrName);

        var selectedId:String = switch (enemyId)
        {
            case "rudinn", "rudinn_dummy": pickWeightedAttack
                ([
                    { id: "rudinn_jewel", weight: 0.5 },
                    { id: "rudinn_spade", weight: 0.5 }
                ]);

            default:
                trace("Default Attack Reached!");
                "rudinn_jewel";
        }

        return create(selectedId, arena, soul, data, target);
    }

    static function pickWeightedAttack(options:Array<AttackOption>):String
    {
        var totalWeight:Float = 0;
        for (option in options)
        {
            totalWeight += option.weight;
        }

        var roll:Float = FlxG.random.float(0, totalWeight);
        var runningTotal:Float = 0;

        for (option in options)
        {
            runningTotal += option.weight;
            if (roll <= runningTotal)
            {
                return option.id;
            }
        }

        return options.length > 0 ? options[0].id : "rudinn_jewel";
    }

    static function normalizeId(value:String):String
    {
        if (value == null)
        {
            return "";
        }

        var normalized:String = value.toLowerCase();
        normalized = StringTools.replace(normalized, " ", "_");
        normalized = StringTools.replace(normalized, "-", "_");
        normalized = StringTools.replace(normalized, ".", "_");
        return normalized;
    }
}