package main.battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.effects.particles.FlxEmitter;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import main.battle.attack.enemy.BaseAttackPattern;

class GameOverSubState extends FlxSubState
{
    public static var deathCount:Int = 0;

    var ogSoul:BaseAttackPattern;
    var breakingSoul:FlxSprite;
    var choiceSoul:FlxSprite;
    var gameOverImage:FlxSprite;
    var deathX:Float = 0;
    var deathY:Float = 0;
    
    var bg:FlxSprite;
    var whiteFade:FlxSprite;
    var blackFade:FlxSprite;

    var mainText:FlxText;
    var subText:FlxText;
    var yesText:FlxText;
    var noText:FlxText;

    var isChoosing:Bool = false;
    var isYes:Bool = true;
    var canReset:Bool = true;
    
    var activeTimers:Array<FlxTimer> = [];
    var soulStartX:Null<Float>;
    var soulStartY:Null<Float>;

    public function new(?soulX:Float, ?soulY:Float)
    {
        super();
        soulStartX = soulX;
        soulStartY = soulY;
    }

    override public function create():Void
    {
        super.create();

        if (FlxG.sound.music != null) { FlxG.sound.music.stop(); }
        bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        bg.scrollFactor.set(0, 0);
        add(bg);

        if (FlxG.camera.angle != 0) FlxG.camera.angle = 0;

        deathX = soulStartX != null ? soulStartX : (FlxG.width - 20) / 2;
        deathY = soulStartY != null ? soulStartY : (FlxG.height - 16) / 2 - 50;

        // 2. Breaking Soul
        breakingSoul = new FlxSprite(deathX, deathY);
        breakingSoul.loadGraphic(AssetPaths.soul__png, true, 20, 16);
        breakingSoul.animation.add("break", [0, 1], 16, false);
        breakingSoul.animation.play("break");
        breakingSoul.scrollFactor.set(0, 0);
        breakingSoul.scale.set(1.5, 1.5);
        add(breakingSoul);

        // Sound: soultear_go
        FlxG.sound.play(AssetPaths.soultear_go__ogg, 1.0, false);

        gameOverImage = new FlxSprite();
        gameOverImage.loadGraphic(AssetPaths.gameOver_text__png);
        gameOverImage.screenCenter();
        gameOverImage.y -= 200;
        gameOverImage.scrollFactor.set(0, 0);
        gameOverImage.alpha = 0;
        gameOverImage.scale.set(2.5, 2.5);
        FlxTween.tween(gameOverImage, {y: gameOverImage.y - 5}, 3.0, {type: PINGPONG, ease: FlxEase.sineInOut});
        add(gameOverImage);

        // 4. Dialogue Texts
        mainText = new FlxText(0, 0, FlxG.width, "");
        mainText.setFormat(AssetPaths.deltarune__otf, 42, FlxColor.WHITE, CENTER);
        mainText.setBorderStyle(OUTLINE, FlxColor.fromRGB(64, 64, 64), 3);
        mainText.screenCenter();
        mainText.y += 60;
        mainText.scrollFactor.set(0, 0);
        mainText.alpha = 0.85;
        FlxTween.tween(mainText, {y: mainText.y - 3}, 0.8, {type: PINGPONG, ease: FlxEase.sineInOut});
        addGlowPulse(mainText);
        add(mainText);

        subText = new FlxText(0, 0, FlxG.width, "");
        subText.setFormat(AssetPaths.deltarune__otf, 42, FlxColor.WHITE, CENTER);
        subText.setBorderStyle(OUTLINE, FlxColor.fromRGB(64, 64, 64), 2);
        subText.screenCenter();
        subText.y += 10;
        subText.scrollFactor.set(0, 0);
        subText.alpha = 0.85;
        FlxTween.tween(subText, {y: subText.y - 3}, 0.8, {type: PINGPONG, ease: FlxEase.sineInOut});
        addGlowPulse(subText);
        add(subText);

        yesText = new FlxText(0, 0, 0, "YES");
        yesText.setFormat(AssetPaths.deltarune__otf, 32, FlxColor.WHITE, CENTER);
        yesText.screenCenter();
        yesText.y += 180;
        yesText.x -= 140;
        yesText.scrollFactor.set(0, 0);
        yesText.alpha = 0;
        add(yesText);

        noText = new FlxText(0, 0, 0, "NO");
        noText.setFormat(AssetPaths.deltarune__otf, 32, FlxColor.WHITE, CENTER);
        noText.screenCenter();
        noText.y += 180;
        noText.x += 140;
        noText.scrollFactor.set(0, 0);
        noText.alpha = 0;
        add(noText);

        // 5. Cursor Soul
        choiceSoul = new FlxSprite(0, 0);
        choiceSoul.loadGraphic(AssetPaths.soul__png, true, 20, 16);
        choiceSoul.animation.add("idle", [0], 0, false);
        choiceSoul.animation.play("idle");
        choiceSoul.scrollFactor.set(0, 0);
        choiceSoul.scale.set(1.5, 1.5);
        choiceSoul.updateHitbox();
        choiceSoul.visible = false;
        choiceSoul.alpha = 0.85;
        add(choiceSoul);

        whiteFade = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.WHITE);
        whiteFade.scrollFactor.set(0, 0);
        whiteFade.alpha = 0;
        add(whiteFade);

        blackFade = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        blackFade.scrollFactor.set(0, 0);
        blackFade.alpha = 0;
        add(blackFade);

        // Shatter soul after 1.2s
        mkTimer(1.2, function(tmplTimer:FlxTimer)
        {
            triggerSoulExplosion();
            FlxG.sound.play(AssetPaths.soulbroken_go__ogg, 1.0, false);
        });

        // Start music & cutscene after 2.8s
        mkTimer(2.8, function(musicTimer:FlxTimer)
        {
            if (FlxG.sound.music != null)
            {
                FlxG.sound.music.stop();
            }

            FlxG.sound.playMusic(AssetPaths.game_over__ogg, 1.0, true);
            startCutsceneSequence();
        });
    }

    function mkTimer(time:Float, callback:FlxTimer->Void, loops:Int = 1):FlxTimer
    {
        var t = new FlxTimer().start(time, callback, loops);
        activeTimers.push(t);
        return t;
    }

    function addGlowPulse(text:FlxText):Void
    {
        FlxTween.tween(text, {alpha: 0.8}, 0.5, {type: PINGPONG, ease: FlxEase.sineInOut});
    }

    function triggerSoulExplosion():Void
    {
        breakingSoul.visible = false;

        var substateBlood:FlxEmitter = new FlxEmitter(deathX + (breakingSoul.width / 2), deathY + (breakingSoul.height / 2));
        substateBlood.launchMode = CIRCLE;
        substateBlood.speed.set(200, 350);
        substateBlood.acceleration.set(0, 350);
        substateBlood.lifespan.set(2, 3.5);
        substateBlood.alpha.set(1, 1, 0, 0);
        substateBlood.scale.set(1.5, 1.5, 2.5, 2.5);
        substateBlood.makeParticles(3, 3, FlxColor.RED, 12);
        
        add(substateBlood);
        substateBlood.start(true, 0, 12);
    }

    function startCutsceneSequence():Void
    {
        // Fade in the Game Over text graphic
        FlxTween.tween(gameOverImage, {alpha: 1}, 2.0);

        // Increased delay to 3.0s to match pacing with the graphic fading in
        mkTimer(3.0, function(_)
        {
            var promptText:String = (deathCount <= 2) ? "WILL YOU TRY AGAIN?" : "DO NOT GIVE UP!";

            typeText(mainText, promptText, 0.08, function()
            {
                FlxTween.tween(yesText, {alpha: 1}, 0.8);
                FlxTween.tween(noText, {alpha: 1}, 0.8, {
                    onComplete: function(_)
                    {
                        isChoosing = true;
                        choiceSoul.visible = true;
                        updateSoulPosition();
                    }
                });
            });
        });
    }

    function typeText(textObj:FlxText, content:String, speed:Float, onComplete:Void->Void):Void
    {
        textObj.text = "";
        textObj.visible = true;
        var count = 0;
        
        mkTimer(speed, function(t:FlxTimer)
        {
            count++;
            textObj.text = content.substr(0, count);
            FlxG.sound.play(AssetPaths.dialogue_normal__ogg, 0.75, false);
            if (count >= content.length && onComplete != null)
            {
                onComplete();
            }
        }, content.length);
    }

    function updateSoulPosition():Void
    {
        if (isYes)
        {
            choiceSoul.x = yesText.x - 30;
            choiceSoul.y = yesText.y + (yesText.height / 2) - (choiceSoul.height / 2);
        }
        else
        {
            choiceSoul.x = noText.x - 30;
            choiceSoul.y = noText.y + (noText.height / 2) - (choiceSoul.height / 2);
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        #if !mobile
        var resetPressed = FlxG.keys.justPressed.R;
        if (resetPressed && canReset)
        {
            quickReset();
        }

        if (isChoosing)
        {
            if (FlxG.keys.justPressed.A || FlxG.keys.justPressed.LEFT)
            {
                if (!isYes)
                {
                    isYes = true;
                    FlxG.sound.play(AssetPaths.menu_select__ogg, 0.75, false);
                    updateSoulPosition();
                }
            }
            else if (FlxG.keys.justPressed.D || FlxG.keys.justPressed.RIGHT)
            {
                if (isYes)
                {
                    isYes = false;
                    FlxG.sound.play(AssetPaths.menu_select__ogg, 0.75, false);
                    updateSoulPosition();
                }
            }

            if (FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.Z || FlxG.keys.justPressed.SPACE)
            {
                isChoosing = false;
                canReset = false;

                if (FlxG.sound.music != null) FlxG.sound.music.stop();
                FlxG.sound.play(AssetPaths.restart_go__ogg, 1.0, false);

                FlxTween.tween(yesText, {alpha: 0}, 0.5);
                FlxTween.tween(noText, {alpha: 0}, 0.5);
                FlxTween.tween(choiceSoul, {alpha: 0}, 0.5, {
                    onComplete: function(_) { choiceSoul.visible = false; }
                });

                if (isYes) executeYes();
                else executeNo();
            }
        }
        #end
    }

    function executeYes():Void
    {
        mkTimer(0.5, function(_)
        {
            mainText.alpha = 1;
            mainText.y -= 150;
            gameOverImage.visible = false; // Hide the graphic when selecting YES
            mainText.text = "THEN THE FUTURE IS IN YOUR HANDS";
            
            FlxTween.tween(whiteFade, {alpha: 1}, 2.0, {
                onComplete: function(_)
                {
                    mkTimer(0.5, function(_)
                    {
                        quickReset();
                    });
                }
            });
        });
    }

    function executeNo():Void
    {
        mkTimer(0.5, function(_)
        {
            mainText.alpha = 1;
            
            typeText(mainText, "THEN THE WORLD WAS COVERED IN DARKNESS", 0.08, function()
            {
                mkTimer(1.0, function(_)
                {
                    FlxTween.tween(blackFade, {alpha: 1}, 1.5, {
                        onComplete: function(_)
                        {
                            mkTimer(1.0, function(_)
                            {
                                #if sys
                                Sys.exit(0);
                                #else trace("Quit not supported.");
                                #end
                            });
                        }
                    });
                });
            });
        });
    }

    function quickReset():Void
    {
        if (FlxG.sound.music != null) FlxG.sound.music.stop();
        FlxG.resetState();
    }

    override public function destroy():Void
    {
        for (t in activeTimers)
        {
            if (t != null) t.cancel();
        }
        super.destroy();
    }
}