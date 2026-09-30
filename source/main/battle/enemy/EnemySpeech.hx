package main.battle.enemy;

import flixel.FlxG;
import flixel.text.FlxText;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.util.FlxColor;

class EnemySpeech extends FlxSpriteGroup
{
    static inline var LETTER_INTERVAL:Float = 0.05;

    var bubble:FlxSprite;
    var textField:FlxText;
    
    var fullText:String = "";
    var charIndex:Int = 0;
    var typeTimer:Float = 0;
    var isTyping:Bool = false;
    
    public function new(x:Float, y:Float, animId:Int, dialogue:String, textSize:Int = 16, textColor:FlxColor = FlxColor.BLACK)
    {
        super(x, y);

        if (animId == 0) animId = 1;

        bubble = new FlxSprite(0, 0);
        bubble.frames = FlxAtlasFrames.fromSparrow(AssetPaths.speech_bubbles_atlas__png, AssetPaths.speech_bubbles_atlas__xml);
        bubble.animation.addByNames("smallLeft", ["speech_bubble_left"], 0, false);
        bubble.animation.addByNames("bigLeft", ["speech_bubble_left2"], 0, false);
        bubble.animation.addByNames("stretchLeft", ["speech_bubble_left3"], 0, false);
        bubble.animation.addByNames("stretchLeftDown", ["speech_bubble_left4"], 0, false);

        switch (animId)
        {
            case 1: bubble.animation.play("smallLeft");
            case 2: bubble.animation.play("bigLeft");
            case 3: bubble.animation.play("stretchLeft");
            case 4: bubble.animation.play("stretchLeftDown");
            default: bubble.animation.play("smallLeft");
        }
        
        add(bubble);

        var paddingX:Float = 0;
        var paddingY:Float = 0;

        textField = new FlxText(paddingX, paddingY, bubble.width - (paddingX * 2), "", textSize);
        textField.color = textColor;
        textField.lineSpacing = -12;
        textField.font = AssetPaths.deltarune__otf;
        add(textField);

        fullText = dialogue;
        startTyping();
    }

    public function startTyping():Void
    {
        charIndex = 0;
        typeTimer = 0;
        textField.text = "";
        isTyping = true;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (!isTyping) return;

        typeTimer += elapsed;
        
        if (typeTimer >= LETTER_INTERVAL)
        {
            typeTimer %= LETTER_INTERVAL;

            if (charIndex < fullText.length)
            {
                charIndex++;
                textField.text = fullText.substr(0, charIndex);

            }
            else
            {
                isTyping = false;
            }
        }
    }
}