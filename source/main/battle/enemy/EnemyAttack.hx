package main.battle.enemy;

import flixel.addons.effects.FlxTrail;
import flixel.tweens.FlxEase;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.group.FlxSpriteGroup;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxTween;
import main.battle.data.PartyMemberData;

class EnemyAttack extends FlxGroup
{
    inline static final arenaBorder:Int = 5;

    var blackFade:FlxSprite;
    var arena:FlxSprite;
    var arenaTrail:FlxTrail;
    var soul:FlxSprite;
    
    var soulSpeed:Float = 220.0;
    var canMove:Bool = false;

    var boxWidth:Int = 250;
    var boxHeight:Int = 250;
    var boxScaleTimer:Float = 0.35;
    var blackFadeAlpha:Float = 0.35;
    var attackTime:Int = 15;

    var isFinished:Bool = false;
    var onCompleteCallback:Void->Void;

    public function new(targetMember:PartyMemberData, onComplete:Void->Void)
    {
        super();
        this.onCompleteCallback = onComplete;

        blackFade = new FlxSprite(0, 0);
        blackFade.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        blackFade.scrollFactor.set(0, 0);
        blackFade.alpha = 0;
        add(blackFade);

        FlxTween.tween(blackFade, {alpha: blackFadeAlpha + 0.15}, (blackFadeAlpha * 2));
        
        arena = new FlxSprite((FlxG.width - boxWidth) / 2, (FlxG.height - 400) / 2 - 30);
        arena.makeGraphic(boxWidth, boxHeight, 0xFF008700);
        arena.scrollFactor.set(0, 0);

        var insideBox = new FlxSprite(arenaBorder, arenaBorder);
        insideBox.makeGraphic(boxWidth - (arenaBorder * 2), boxHeight - (arenaBorder * 2), FlxColor.BLACK);
        arena.stamp(insideBox, arenaBorder, arenaBorder);

        arena.centerOrigin();

        arenaTrail = new FlxTrail(arena, null, 120, 1, 0.4, 0.03);
        arenaTrail.scrollFactor.set(0, 0);


        add(arena);
        add(arenaTrail);

        arena.scale.set(0.05, 0.05);
        arena.angle = -270;

        FlxTween.tween(arena, {"scale.x": 1, "scale.y": 1, angle: 0}, boxScaleTimer + (boxScaleTimer / 2),
        {
            onComplete: function(_)
            {
                spawnSoul();
                canMove = true;

                new FlxTimer().start(5.0, function(_)
                {
                    endAttack();
                });
            }
        });
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (!canMove || isFinished || soul == null) return;

        var moveX:Float = 0;
        var moveY:Float = 0;

        var leftInput = (FlxG.keys.pressed.LEFT || FlxG.keys.pressed.A);
        var rightInput = (FlxG.keys.pressed.RIGHT || FlxG.keys.pressed.D);
        var upInput = (FlxG.keys.pressed.UP || FlxG.keys.pressed.W);
        var downInput = (FlxG.keys.pressed.DOWN || FlxG.keys.pressed.S);

        if (leftInput) moveX -= 1;
        if (rightInput) moveX += 1;
        if (upInput) moveY -= 1;
        if (downInput) moveY += 1;

        if (moveX != 0 && moveY != 0)
        {
            var length = Math.sqrt(moveX * moveX + moveY * moveY);
            moveX /= length;
            moveY /= length;
        }

        soul.x += moveX * soulSpeed * elapsed;
        soul.y += moveY * soulSpeed * elapsed;

        var leftBound = arena.x + 4;
        var rightBound = arena.x + arena.width - 4 - soul.width;
        var topBound = arena.y + 4;
        var bottomBound = arena.y + arena.height - 4 - soul.height;

        if (soul.x < leftBound) soul.x = leftBound;
        if (soul.x > rightBound) soul.x = rightBound;
        if (soul.y < topBound) soul.y = topBound;
        if (soul.y > bottomBound) soul.y = bottomBound;
    }

    function spawnSoul():Void
    {
        soul = new FlxSprite(arena.x + boxWidth / 2 - 10, arena.y + boxHeight / 2 - 10);
        soul.loadGraphic(AssetPaths.soul__png, true, 20, 16);
        soul.animation.add("idle", [0], 0, false);
        soul.animation.play("idle");
        soul.color = FlxColor.RED;
        soul.scale.set(1.5, 1.5);
        soul.updateHitbox();
        add(soul);
    }

    function endAttack():Void
    {
        if (isFinished) return;
        isFinished = true;
        canMove = false;
        FlxTween.tween(blackFade, {alpha: 0}, 1);

        FlxTween.tween(arena, {"scale.x": 0.05, "scale.y": 0.05, angle: 180}, boxScaleTimer,
        {
            onComplete: function(_)
            {
                if (arenaTrail != null) arenaTrail.destroy();
                if (onCompleteCallback != null) onCompleteCallback();
                destroy();
            }
        });
    }

    override public function destroy():Void
    {
        if (arenaTrail != null)
        {
            arenaTrail.destroy();
            arenaTrail = null;
        }
        super.destroy();
    }
}