package main.battle.attack.enemy;

import flixel.FlxSprite;
import main.battle.attack.enemy.attacks.RudinnAttacks.RudinnJewelAttack;
import main.battle.attack.enemy.attacks.RudinnAttacks.RudinnSpadeSwarm;
import main.battle.data.PartyMemberData;

/**
 * Factory for instantiating enemy attack patterns by ID or name from JSON.
 * Add new enemy attack mappings here to make them available across the battle system.
 */
class AttackFactory
{
    public static function create(attackIdOrName:String, arena:FlxSprite, soul:FlxSprite, data:Dynamic, ?target:PartyMemberData):BaseAttackPattern
    {
        var normalizedId:String = attackIdOrName != null ? attackIdOrName.toLowerCase() : "";

        if (normalizedId.indexOf("jewel") != -1 || normalizedId == "ruddin_a")
        {
            return new RudinnJewelAttack(arena, soul, data, target);
        }
        else if (normalizedId.indexOf("spade") != -1 || normalizedId == "ruddin_b" || normalizedId.indexOf("slow") != -1 && normalizedId.indexOf("jewel") == -1)
        {
            return new RudinnSpadeSwarm(arena, soul, data, target);
        }

        // Default fallback attack
        return new RudinnJewelAttack(arena, soul, data, target);
    }
}