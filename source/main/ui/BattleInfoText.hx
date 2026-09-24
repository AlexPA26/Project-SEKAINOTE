package main.ui;

import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class BattleInfoText extends FlxText
{
    static inline var LETTER_INTERVAL:Float = 0.05;
    static inline var FONT_SIZE:Int = 34;

    var fullText:String = "";
    var charIndex:Int = 0;
    var typeTimer:Float = 0;
    public var isTyping:Bool = false;
    public var canSkip:Bool = true;
    var onComplete:Void->Void;

    public function new(x:Float, y:Float, content:String, ?onDone:Void->Void, skippable:Bool = true)
    {
        super(x, y, 0, "");

        canSkip = skippable;
        fullText = content;
        onComplete = onDone;
        
        setFormat(AssetPaths.deltarune__otf, FONT_SIZE, FlxColor.WHITE, LEFT, FlxTextBorderStyle.NONE);
        lineSpacing = -16;
        scrollFactor.set(0, 0);

        startTyping();
    }

    public function startTyping():Void
    {
        charIndex = 0;
        typeTimer = 0;
        text = "";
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
                text = fullText.substr(0, charIndex);
                
                FlxG.sound.play(AssetPaths.dialogue_normal__ogg, 0.75, false);
            }
            else
            {
                finishTyping();
            }
        }

    }

    public function displayNewText(newContent:String, skippable:Bool = true):Void
    {
        fullText = newContent;
        canSkip = skippable;
        visible = true;
        startTyping();
    }

    public function hide():Void
    {
        isTyping = false;
        visible = false;
    }

    public function finishTyping():Void
    {
        isTyping = false;
                
        text = fullText;
        charIndex = fullText.length;
        
        var cb = onComplete;
        onComplete = null;
        if (cb != null) cb();
    }
}