package main.battle.data;

enum StatModifierType
{
    ATTACK_UP;
    ATTACK_DOWN;
    DEFENSE_UP;
    DEFENSE_UP_X2;
    DEFENSE_DOWN;
}

class StatModifier
{
    public var type:StatModifierType;
    public var value:Float; // Multiplier or flat bonus
    public var turnsRemaining:Int;

    public function new(type:StatModifierType, value:Float = 1.0, turnsRemaining:Int = 3)
    {
        this.type = type;
        this.value = value;
        this.turnsRemaining = turnsRemaining;
    }
}

