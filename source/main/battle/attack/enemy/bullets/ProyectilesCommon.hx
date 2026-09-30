package main.battle.attack.enemy.bullets;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxAngle;

class BaseProjectile extends FlxSprite
{
    public var damage:Int = 15;
    public var hasHitPlayer:Bool = false;
    public var hasGrazed:Bool = false;
    public var lifetime:Float = 0;
    public var maxLifetime:Float = 12.0;
    public var autoAngle:Bool = false;

    public function new(x:Float, y:Float, damage:Int = 15)
    {
        super(x, y);
        this.damage = damage;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        lifetime += elapsed;
        if (lifetime >= maxLifetime)
        {
            kill();
            return;
        }

        if (autoAngle && (velocity.x != 0 || velocity.y != 0))
        {
            angle = FlxAngle.asDegrees(Math.atan2(velocity.y, velocity.x)) + 90;
        }

        // Kill if completely off screen bounds by a margin
        if (x < -100 || x > FlxG.width + 100 || y < -100 || y > FlxG.height + 100)
        {
            kill();
        }
    }
}

class ProyectileJewel extends BaseProjectile
{
    public function new(x:Float, y:Float, framerate:Int = 8, damage:Int = 15)
    {
        super(x, y, damage);
        loadGraphic(AssetPaths.atk_jewel__png, true, 19, 33, false);
        animation.add("default", [0, 1, 2], framerate, true);
        animation.play("default");
        
        // Slightly tighter collision hitbox for better dodging feel
        setSize(13, 17);
        centerOffsets(true);
    }
}

class ProyectileSpade extends BaseProjectile
{
    public function new(x:Float, y:Float, framerate:Int = 8, damage:Int = 15)
    {
        super(x, y, damage);
        loadGraphic(AssetPaths.atk_spades__png, true, 34, 34, false);
        animation.add("default", [2, 3], framerate, true);
        animation.play("default");

        setSize(18, 18);
        centerOffsets(true);
    }
}

class ProyectileClub extends BaseProjectile
{
    public function new(x:Float, y:Float, framerate:Int = 8, damage:Int = 15)
    {
        super(x, y, damage);
        loadGraphic(AssetPaths.atk_spades__png, true, 34, 34, false);
        animation.add("default", [0, 1], framerate, true);
        animation.play("default");

        setSize(18, 18);
        centerOffsets(true);
    }
}

class ProyectileBullet extends BaseProjectile
{
    public function new(x:Float, y:Float, damage:Int = 15)
    {
        super(x, y, damage);
        loadGraphic(AssetPaths.atk_bullet__png, false);

        setSize(12, 12);
        centerOffsets(true);
    }
}

class ProyectileSmoke extends BaseProjectile
{
    public function new(x:Float, y:Float, damage:Int = 15)
    {
        super(x, y, damage);
        loadGraphic(AssetPaths.atk_smoke__png, false);
    }
}