package main.battle.enemy;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.addons.effects.FlxTrail;
import flixel.group.FlxGroup;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import main.battle.TensionBar;
import main.battle.attack.enemy.AttackFactory;
import main.battle.attack.enemy.BaseAttackPattern;
import main.battle.attack.enemy.bullets.ProyectilesCommon.BaseProjectile;
import main.battle.data.PartyMemberData;
import main.player.PlayerBattle;

class EnemyAttack extends FlxGroup
{
    inline static final arenaBorder:Int = 5;

    public var blackFade:FlxSprite;
    public var arena:FlxSprite;
    public var arenaTrail:FlxTrail;
    public var soul:FlxSprite;
    public var grazeHitbox:FlxSprite;
    public var grazedObjects:Array<FlxObject> = [];

    public var currentPattern:BaseAttackPattern;
    public var targetMember:PartyMemberData;
    public var attackData:Dynamic;
    public var tensionBar:TensionBar;
    public var playerBattle:PlayerBattle;

    var soulSpeed:Float = 240;
    var canMove:Bool = false;
    var invincibleTimer:Float = 0;

    var boxWidth:Int = 220;
    var boxHeight:Int = 220;
    var boxScaleTimer:Float = 0.35;
    var blackFadeAlpha:Float = 0.35;

    var isFinished:Bool = false;
    var onCompleteCallback:Void->Void;
    var onHpChangedCallback:Void->Void;

    public function new(targetMember:PartyMemberData, attackData:Dynamic, ?tensionBar:TensionBar, ?playerBattle:PlayerBattle, ?onHpChanged:Void->Void, ?onComplete:Void->Void)
    {
        super();
        this.targetMember = targetMember;
        this.attackData = attackData;
        this.tensionBar = tensionBar;
        this.playerBattle = playerBattle;
        this.onHpChangedCallback = onHpChanged;
        this.onCompleteCallback = onComplete;

        // 1. Setup and start the black background fade
        blackFade = new FlxSprite(0, 0);
        blackFade.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        blackFade.scrollFactor.set(0, 0);
        blackFade.alpha = 0;
        add(blackFade);

        FlxTween.tween(blackFade, {alpha: blackFadeAlpha + 0.15}, (blackFadeAlpha * 2));
    }

    public function startArena():Void
    {
        arena = new FlxSprite((FlxG.width - boxWidth) / 2, (FlxG.height - 360) / 2 - 30);
        arena.makeGraphic(boxWidth, boxHeight, 0xFF00a300);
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
                spawnGrazeHitbox();
                startPattern();
                canMove = true;
            }
        });
    }

    function spawnSoul():Void
    {
        soul = new FlxSprite(arena.x + boxWidth / 2 - 10, arena.y + boxHeight / 2 - 10);
        soul.loadGraphic(AssetPaths.soul__png, true, 20, 16);
        soul.animation.add("idle", [0], 0, false);
        soul.animation.play("idle");
        soul.scale.set(1.5, 1.5);
        soul.updateHitbox();
        // Set precision hitbox size for fair dodging
        soul.setSize(10, 10);
        soul.centerOffsets(true);
        soul.alpha = 0;
        add(soul);

        FlxTween.tween(soul, {alpha: 1}, 0.35);
    }

    function spawnGrazeHitbox():Void
    {
        grazeHitbox = new FlxSprite();
        grazeHitbox.loadGraphic(AssetPaths.battle_glaze__png, false);
        grazeHitbox.alpha = 0;
        grazeHitbox.scrollFactor.set(0, 0);
        add(grazeHitbox);

        grazedObjects = [];
    }

    function startPattern():Void
    {
        var attackName:String = (attackData != null && attackData.name != null) ? attackData.name : "jewel";
        currentPattern = AttackFactory.create(attackName, arena, soul, attackData, targetMember);
        
        currentPattern.onFinish = function()
        {
            endAttack();
        };

        add(currentPattern);
        currentPattern.start();
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (!canMove || isFinished || soul == null) return;

        // --- SOUL MOVEMENT ---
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

        // Constrain soul inside arena boundaries
        var leftBound = arena.x + arenaBorder;
        var rightBound = arena.x + arena.width - arenaBorder - soul.width;
        var topBound = arena.y + arenaBorder;
        var bottomBound = arena.y + arena.height - arenaBorder - soul.height;

        if (soul.x < leftBound) soul.x = leftBound;
        if (soul.x > rightBound) soul.x = rightBound;
        if (soul.y < topBound) soul.y = topBound;
        if (soul.y > bottomBound) soul.y = bottomBound;

        // --- GRAZE HITBOX POSITION & FADING ---
        if (grazeHitbox != null)
        {
            grazeHitbox.x = soul.x + (soul.width / 2) - (grazeHitbox.width / 2);
            grazeHitbox.y = soul.y + (soul.height / 2) - (grazeHitbox.height / 2);

            if (grazeHitbox.alpha > 0)
            {
                grazeHitbox.alpha -= elapsed * 3;
                if (grazeHitbox.alpha < 0) grazeHitbox.alpha = 0;
            }
        }

        // Clean dead objects from grazed tracking
        var i:Int = grazedObjects.length;
        while (i-- > 0)
        {
            var obj = grazedObjects[i];
            if (obj == null || !obj.exists || !obj.alive)
            {
                grazedObjects.splice(i, 1);
            }
        }

        // --- GRAZE OVERLAP CHECK ---
        if (currentPattern != null && currentPattern.dangerObjects != null && grazeHitbox != null)
        {
            FlxG.overlap(grazeHitbox, currentPattern.dangerObjects, function(hitbox:FlxObject, hazard:FlxObject)
            {
                if (!grazedObjects.contains(hazard))
                {
                    grazedObjects.push(hazard);

                    var tpInc:Float = (attackData != null && attackData.tpIncrease != null) ? attackData.tpIncrease : 1.5;
                    if (tensionBar != null)
                    {
                        tensionBar.addTP(tpInc);
                    }

                    grazeHitbox.alpha = 0.6;
                    FlxG.sound.play(AssetPaths.graze__ogg, 0.5, false);
                }
            });
        }

        // --- DAMAGE COLLISION CHECK ---
        if (invincibleTimer > 0)
        {
            invincibleTimer -= elapsed;
            soul.alpha = 0.5;
        }
        else
        {
            soul.alpha = 1.0;

            if (currentPattern != null && currentPattern.dangerObjects != null)
            {
                FlxG.overlap(soul, currentPattern.dangerObjects, function(s:FlxObject, hazard:FlxObject)
                {
                    var proj:BaseProjectile = Std.isOfType(hazard, BaseProjectile) ? cast hazard : null;
                    if (proj != null && proj.hasHitPlayer) return;

                    invincibleTimer = 1.5;
                    if (proj != null) proj.hasHitPlayer = true;

                    var dmg = (proj != null) ? proj.damage : 15;
                    var defReduction = (targetMember != null) ? Math.round(targetMember.defense * 0.3) : 0;
                    var finalDmg = Std.int(Math.max(1, dmg - defReduction));

                    if (targetMember != null)
                    {
                        targetMember.takeDamage(finalDmg);
                    }

                    FlxG.sound.play(AssetPaths.player_hit__ogg, 0.85, false);
                    FlxG.camera.shake(0.005, 0.085);

                    if (playerBattle != null)
                    {
                        playerBattle.playAnim("hurt", true);

                        new FlxTimer().start(1, function(_) 
                        {
                            if (playerBattle != null && playerBattle.animation.curAnim != null && playerBattle.animation.curAnim.name == "hurt")
                            {
                                if (targetMember != null && targetMember.isDefending)
                                {
                                    playerBattle.playAnim("defend", true);
                                }
                                else
                                {
                                    playerBattle.playAnim("idleBattle", true);
                                }
                            }
                        });
                    }

                    if (onHpChangedCallback != null)
                    {
                        onHpChangedCallback();
                    }

                    if (targetMember != null && targetMember.isDowned())
                    {
                        if (playerBattle != null)
                        {
                            playerBattle.playAnim("down", true);
                        }
                        endAttack(true);
                    }
                });
            }
        }
    }

    public function endAttack(instant:Bool = false):Void
    {
        if (isFinished) return;
        isFinished = true;
        canMove = false;

        if (currentPattern != null)
        {
            currentPattern.isFinished = true;
        }

        if (instant)
        {
            if (arenaTrail != null) arenaTrail.destroy();
            if (onCompleteCallback != null) onCompleteCallback();
            destroy();
            return;
        }

        FlxTween.tween(blackFade, {alpha: 0}, 0.5);
        if (soul != null) FlxTween.tween(soul, {alpha: 0}, 0.5);
        if (grazeHitbox != null) FlxTween.tween(grazeHitbox, {alpha: 0}, 0.3);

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
        if (currentPattern != null)
        {
            currentPattern.destroy();
            currentPattern = null;
        }
        super.destroy();
    }
}