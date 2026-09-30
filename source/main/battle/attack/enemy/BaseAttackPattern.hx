package main.battle.attack.enemy;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import main.battle.attack.enemy.bullets.ProyectilesCommon.BaseProjectile;
import main.battle.data.PartyMemberData;

/**
 * Base class for all modular Enemy Attack Patterns.
 * Inherit from this class and override `start()` and `updatePattern()` to create new attacks easily!
 */
class BaseAttackPattern extends FlxGroup
{
    public var arena:FlxSprite;
    public var soul:FlxSprite;
    public var attackData:Dynamic;
    public var targetMember:PartyMemberData;

    /** Group holding all active hazards/projectiles during this pattern */
    public var dangerObjects:FlxTypedGroup<BaseProjectile>;

    public var duration:Float = 6.0;
    public var elapsedTime:Float = 0;
    public var isFinished:Bool = false;
    public var baseDamage:Int = 15;

    public var onPlayerHit:Int->Void;
    public var onFinish:Void->Void;

    public function new(arena:FlxSprite, soul:FlxSprite, data:Dynamic, ?target:PartyMemberData)
    {
        super();
        this.arena = arena;
        this.soul = soul;
        this.attackData = data;
        this.targetMember = target;

        if (data != null)
        {
            if (data.duration != null && data.duration > 0)
                duration = data.duration;
            if (data.damage != null && data.damage > 0)
                baseDamage = data.damage;
        }

        dangerObjects = new FlxTypedGroup<BaseProjectile>();
        add(dangerObjects);
    }

    /**
     * Called when the arena finishes appearing and the soul is active.
     * Initialize timers, spawn routines, or initial bullet waves here.
     */
    public function start():Void
    {
        elapsedTime = 0;
        isFinished = false;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (isFinished) return;

        elapsedTime += elapsed;

        updatePattern(elapsed);

        if (elapsedTime >= duration)
        {
            endAttack();
        }
    }

    /**
     * Override this method to implement continuous spawning or custom movement logic.
     */
    public function updatePattern(elapsed:Float):Void
    {
        // Custom pattern logic goes here in child classes
    }

    /**
     * Helper to spawn and register a projectile into dangerObjects.
     */
    public function addBullet<T:BaseProjectile>(bullet:T):T
    {
        dangerObjects.add(bullet);
        return bullet;
    }

    public function getSoulCenter():FlxPoint
    {
        if (soul != null)
            return FlxPoint.get(soul.x + soul.width / 2, soul.y + soul.height / 2);
        return FlxPoint.get(arena.x + arena.width / 2, arena.y + arena.height / 2);
    }

    public function getArenaBounds():FlxRect
    {
        if (arena != null)
            return FlxRect.get(arena.x, arena.y, arena.width, arena.height);
        return FlxRect.get(0, 0, FlxG.width, FlxG.height);
    }

    public function endAttack():Void
    {
        if (isFinished) return;
        isFinished = true;

        if (onFinish != null)
        {
            onFinish();
        }
    }

    override public function destroy():Void
    {
        if (dangerObjects != null)
        {
            dangerObjects.clear();
        }
        super.destroy();
    }
}