package main.ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class DialogueNormal extends FlxGroup
{
    static inline var BOX_WIDTH:Int = 865;
    static inline var BOX_HEIGHT:Int = 210;
    static inline var LETTER_INTERVAL:Float = 0.03;
    static inline var TEXT_PADDING:Int = 25;
    static inline var FONT_SIZE:Int = 36;

    var state:PlayState;
    var box:FlxSprite;
    var textField:FlxText;

    var lines:Array<String> = [];
    var lineIndex:Int = 0;
    var charIndex:Int = 0;
    var typing:Bool = false;
    var dialogueActive:Bool = false;
    var typeTimer:Float = 0;
    var onComplete:Void->Void;

    public function new(state:PlayState)
    {
        super();
        
        this.state = state;

        box = new FlxSprite(0, 0);
        box.loadGraphic(AssetPaths.dialogue_normal__png, false);
        box.x = (FlxG.width - BOX_WIDTH) / 2;
        box.y = FlxG.height - BOX_HEIGHT - 45;
        box.scrollFactor.set(0, 0);
        add(box);

        textField = new FlxText(box.x + TEXT_PADDING + 25, box.y + TEXT_PADDING, BOX_WIDTH - (TEXT_PADDING * 2) - 25, "");
        textField.setFormat("assets/fonts/deltarune.otf", FONT_SIZE, FlxColor.WHITE, LEFT, FlxTextBorderStyle.NONE);
        textField.lineSpacing = -16;
        textField.scrollFactor.set(0, 0);
        add(textField);

        visible = false;
    }

    public function say(dialogueLines:Array<String>, onDone:Void->Void):Void
    {
        lines = dialogueLines;
        lineIndex = 0;
        onComplete = onDone;
        dialogueActive = true;
        visible = true;
        startLine();
    }

    function startLine():Void
    {
        if (lineIndex < 0 || lineIndex >= lines.length || lines[lineIndex] == null)
        {
            finish();
            return;
        }

        charIndex = 0;
        typeTimer = 0;
        textField.text = "";
        typing = true;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (!dialogueActive) return;

        if (typing && lineIndex < lines.length)
        {
            typeTimer += elapsed;
            if (typeTimer >= LETTER_INTERVAL)
            {
                typeTimer %= LETTER_INTERVAL;
                var currentLine = lines[lineIndex];

                if (charIndex < currentLine.length)
                {
                    charIndex++;
                    textField.text = currentLine.substr(0, charIndex);
                    FlxG.sound.play(AssetPaths.dialogue_normal__ogg, 0.85, false);
                }
                else
                {
                    typing = false;
                }
            }
        }

        if (FlxG.keys.anyJustPressed([Z, ENTER]))
        {
            if (typing)
            {
                charIndex = lines[lineIndex].length;
                textField.text = lines[lineIndex];
                typing = false;
            }
            else
            {
                lineIndex++;
                if (lineIndex >= lines.length)
                {
                    finish();
                }
                else
                {
                    startLine();
                }
            }
        }
    }

    function finish():Void
    {
        dialogueActive = false;
        visible = false;

        var cb = onComplete;
        onComplete = null;
        if (cb != null) cb();
    }
}