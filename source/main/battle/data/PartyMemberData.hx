package main.battle.data;

class PartyMemberData
{
    public var id:String;
    public var name:String;
    public var currentHp:Int;
    public var maxHp:Int;
    public var attack:Int;
    public var defense:Int;
    public var isDefending:Bool = false;
    
    public var downCount:Int = 0;
    public var actionUsed:Bool = false;
    public var targetWeight:Float = 1.0;
    
    public var modifiers:Array<StatModifier> = [];

    public function new(id:String, name:String, maxHp:Int, attack:Int = 20, defense:Int = 10)
    {
        this.id = id;
        this.name = name;
        this.maxHp = maxHp;
        this.currentHp = maxHp;
        this.attack = attack;
        this.defense = defense;
    }

    public function isDowned():Bool
    {
        return currentHp <= 0;
    }

    public function takeDamage(amount:Int):Void
    {
        var appliedDamage:Int = amount;

        if (isDefending)
        {
            appliedDamage = Math.ceil(amount * 0.67);
            if (appliedDamage < 1 && amount > 0)
            {
                appliedDamage = 1;
            }
        }

        currentHp -= appliedDamage;
        if (currentHp <= 0)
        {
            currentHp = 0;
            downCount++;
        }
    }

    public function heal(amount:Int):Void
    {
        currentHp += amount;
        if (currentHp > maxHp)
            currentHp = maxHp;
    }

    public function resetTurn():Void
    {
        actionUsed = false;
        isDefending = false;
    }

    public function getEffectiveAttack():Int
    {
        var mult:Float = 1.0;
        for (mod in modifiers)
        {
            switch (mod.type)
            {
                case ATTACK_UP: mult *= (1.0 + mod.value);
                case ATTACK_DOWN: mult *= Math.max(0.2, 1.0 - mod.value);
                default:
            }
        }
        return Math.round(attack * mult);
    }
}

