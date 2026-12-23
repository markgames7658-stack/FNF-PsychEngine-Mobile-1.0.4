package states;import flixel.addons.transition.FlxTransitionableState;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.text.FlxText.FlxTextFormat;
import flixel.text.FlxText.FlxTextFormatMarkerPair;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

class RetroTitleWarnings extends MusicBeatState
{
	private var DEFAULT_FONT:String = 'Kenyan Coffee Rg.otf';
	private var TWEEN_DURATION:Float = 0.3;
	private var SOUND_VOLUME:Float = 0.7;
	private var BLACK_SCREEN_DELAY:Float = 2.0;

	private var COLOR_YELLOW:FlxColor = FlxColor.YELLOW;
	private var COLOR_MAGENTA:FlxColor = FlxColor.fromString('#FF55FF');
	private var COLOR_RED:FlxColor = FlxColor.fromString('#FF5555');

	private var disclaimerQueue:Array<String> = new Array<String>();
	private var currentIndex:Int = 0;
	private var disableInput:Bool = false;

	private var allTexts:Array<FlxText> = new Array<FlxText>();
	private var allSprites:Array<FlxSprite> = new Array<FlxSprite>();
	private var continueText:FlxText;
	private var continueTextHover:FlxText;
	private var continueTextHoverTween:FlxTween;
	private var disclaimerSprites:Array<FlxSprite> = new Array<FlxSprite>();
	private var fadeSprite:FlxSprite;

	private var checkboxBase:FlxSprite;
	private var checkboxCheckmark:FlxSprite;
	private var checkboxLabel:FlxText;
	private var checkboxLabelHover:FlxText;
	private var checkboxLabelTween:FlxTween;
	private var checkboxVisible:Bool = false;
	private var checkboxChecked:Bool = false;
	private var checkboxX:Float = 0;
	private var checkboxY:Float = 0;
	private var checkboxHitbox:FlxObject;

	private var enableButton:FlxText;
	private var disableButton:FlxText;
	private var enableButtonHover:FlxText;
	private var disableButtonHover:FlxText;
	private var enableButtonTween:FlxTween;
	private var disableButtonTween:FlxTween;
	private var suggestiveEnabled:Bool = true;

	public function new()
	{
		super();
	}

	override function create():Void
	{
		super.create();

		var bg = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		#if !mobile
		if (FlxG.mouse != null)
		{
			FlxG.mouse.visible = true;
		}
		#end

		setupDisclaimerQueue();
		showNextDisclaimer();
	}

	private function setupDisclaimerQueue():Void
	{
		disclaimerQueue = new Array<String>();

		if (FlxG.save.data.retroTitleDisclaimer != true)
			disclaimerQueue.push('general');

		if (FlxG.save.data.retroTitleDisclaimerSuggestive != true)
			disclaimerQueue.push('suggestive');

		if (disclaimerQueue.length == 0)
		{
			goToTitleState();
		}
	}

	private function showNextDisclaimer():Void
	{
		if (currentIndex >= disclaimerQueue.length)
		{
			startBlackScreenPause();
			return;
		}

		clearUI();

		var disclaimerType:String = disclaimerQueue[currentIndex++];
		disableInput = true;
		continueText = null;
		continueTextHover = null;

		fadeSprite = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		fadeSprite.alpha = 0;

		switch (disclaimerType)
		{
			case 'general':
				showGeneralDisclaimer();
			case 'suggestive':
				showSuggestiveDisclaimer();
		}

		add(fadeSprite);
		allSprites.push(fadeSprite);
	}

	private function startBlackScreenPause():Void
	{
		clearUI();
		disableInput = true;

		new FlxTimer().start(BLACK_SCREEN_DELAY, function(tmr:FlxTimer)
		{
			goToTitleState();
		});
	}

	private function proceed():Void
	{
		if (currentIndex <= 0 || currentIndex > disclaimerQueue.length)
			return;

		var disclaimerType:String = disclaimerQueue[currentIndex - 1];

		switch (disclaimerType)
		{
			case 'general':
				if (checkboxChecked)
					FlxG.save.data.retroTitleDisclaimer = true;

			case 'suggestive':
				FlxG.save.data.retroSuggestive = suggestiveEnabled;
				if (checkboxChecked)
					FlxG.save.data.retroTitleDisclaimerSuggestive = true;
		}

		FlxG.save.flush();
		showNextDisclaimer();
	}

	private function goToTitleState():Void
	{
		FlxTransitionableState.skipNextTransIn = true;
		FlxTransitionableState.skipNextTransOut = true;
		MusicBeatState.switchState(new TitleState());
	}

	private function showGeneralDisclaimer():Void
	{
		disableInput = true;
		fadeSprite.alpha = 1;
		FlxTween.tween(fadeSprite, {alpha: 0}, 1, {ease: FlxEase.quadIn});

		var title = addTitle("DISCLAIMER", 50, 72, FlxColor.RED);

		var body = "This is a <y>fan-made<y> mobile port of Vs. RetroSpecter - Part Two: Infernadise.\nTeam Respec owns the Infernadise universe and the original mod.\n\n Infernadise is also not tied to any actual religions or beliefs. Demons are just cool.\n\n Also, this mod contains <y>flashing lights/images<y>\n(which can be <y>disabled<y> in the options).";
		var bodyText = createBodyText(0, 200, 0, body, 27);

		var baseSize:Int = 220;

		var retro = new FlxSprite(FlxG.width / 2 + 160, 0).loadGraphic(Paths.image('ui/disclaimer/retrodisclaimer'));
		if (retro.width > 0)
		{
			retro.setGraphicSize(baseSize);
			retro.updateHitbox();
		}
		disclaimerSprites.push(retro);

		var wife = new FlxSprite(retro.x + 210, retro.y + 20).loadGraphic(Paths.image('ui/disclaimer/wifedisclaimer'));
		if (wife.width > 0)
		{
			wife.setGraphicSize(baseSize + 10);
			wife.updateHitbox();
		}
		disclaimerSprites.push(wife);

		var izzy = new FlxSprite(retro.x + 210, retro.y + 300).loadGraphic(Paths.image('ui/disclaimer/izzydisclaimer'));
		if (izzy.width > 0)
		{
			izzy.setGraphicSize(baseSize + 30);
			izzy.updateHitbox();
		}
		disclaimerSprites.push(izzy);

		var atro = new FlxSprite(FlxG.width / 2 - 380, 0).loadGraphic(Paths.image('ui/disclaimer/atrodisclaimer'));
		if (atro.width > 0)
		{
			atro.setGraphicSize(baseSize + 10);
			atro.updateHitbox();
		}

		var dozy = new FlxSprite(atro.x - 250, atro.y + 300).loadGraphic(Paths.image('ui/disclaimer/dozydisclaimer'));
		if (dozy.width > 0)
		{
			dozy.setGraphicSize(baseSize + 30);
			dozy.updateHitbox();
		}
		disclaimerSprites.push(dozy);

		var insatian = new FlxSprite(atro.x - 222, atro.y - 3).loadGraphic(Paths.image('ui/disclaimer/insatiandisclaimer'));
		if (insatian.width > 0)
		{
			insatian.setGraphicSize(baseSize + 70);
			insatian.updateHitbox();
		}
		disclaimerSprites.push(insatian);

		disclaimerSprites.push(atro);

		var baseDelay:Float = 0.3;
		for (i in 0...disclaimerSprites.length)
		{
			var sprite = disclaimerSprites[i];
			sprite.antialiasing = false;
			sprite.alpha = 0;
			add(sprite);
			allSprites.push(sprite);

			FlxTween.tween(sprite, {alpha: 1}, 0.4, {startDelay: i * 0.2 + baseDelay, ease: FlxEase.quadIn});
		}

		title.alpha = 0;
		bodyText.alpha = 0;

		add(bodyText);
		allTexts.push(bodyText);

		FlxTween.tween(title, {alpha: 1}, 0.3, {ease: FlxEase.quadIn});
		FlxTween.tween(bodyText, {alpha: 1}, 0.3, {ease: FlxEase.quadIn});

		createContinueText(bodyText.y + bodyText.height + 50, "I UNDERSTAND AND WISH TO CONTINUE");
		createCheckbox(continueText.y + continueText.height + 5);

		var otherTextDelay:Float = 1.6;
		continueText.alpha = 0;
		checkboxLabel.alpha = 0;
		checkboxBase.alpha = 0;
		checkboxCheckmark.alpha = 0;

		FlxTween.tween(continueText, {alpha: 1}, 0.3, {
			startDelay: otherTextDelay,
			ease: FlxEase.quadIn,
			onComplete: function(_) {
				disableInput = false;
			}
		});
		FlxTween.tween(checkboxLabel, {alpha: 1}, 0.3, {startDelay: otherTextDelay + 0.5, ease: FlxEase.quadIn});
		FlxTween.tween(checkboxBase, {alpha: 1}, 0.3, {startDelay: otherTextDelay + 0.5, ease: FlxEase.quadIn});
		FlxTween.tween(checkboxCheckmark, {alpha: 1}, 0.3, {startDelay: otherTextDelay + 0.5, ease: FlxEase.quadIn});
	}

	private function proceedGeneralDisclaimer():Void
	{
		disableInput = true;
		var tweenTime:Float = 0.5;
		var easing = FlxEase.quadIn;

		FlxTween.tween(fadeSprite, {alpha: 1}, tweenTime + 0.5, {
			ease: FlxEase.quadOut,
			onComplete: function(_) {
				proceed();
			}
		});

		FlxTween.tween(disclaimerSprites[0], {y: -disclaimerSprites[0].height * 2}, tweenTime, {ease: easing});
		FlxTween.tween(disclaimerSprites[1], {x: FlxG.width + disclaimerSprites[1].width, y: -disclaimerSprites[1].height}, 0.3, {ease: easing});
		FlxTween.tween(disclaimerSprites[2], {x: FlxG.width + disclaimerSprites[1].width}, tweenTime, {ease: easing});

		FlxTween.tween(disclaimerSprites[3], {x: (FlxG.width + disclaimerSprites[1].width) * -1}, tweenTime, {ease: easing});
		FlxTween.tween(disclaimerSprites[4], {x: (FlxG.width + disclaimerSprites[1].width) * -1, y: -disclaimerSprites[4].height}, tweenTime, {ease: easing});
		FlxTween.tween(disclaimerSprites[5], {y: -disclaimerSprites[0].height * 2}, tweenTime, {ease: easing});
	}

	private function showSuggestiveDisclaimer():Void
	{
		disableInput = true;
		fadeSprite.alpha = 0;

		var title = addTitle("SUGGESTIVE CONTENT WARNING", 50, 72, COLOR_MAGENTA);

		var body = "Sakuroma's final song has <m>very suggestive<m> poses, voice lines, and elements in the background.\n\nWould you like to <m>keep<m> these <m>enabled<m> or <m>disable<m> them? (This can be changed in the options menu at any point.)";
		var bodyText = createBodyText(0, 180, 0, body, 30);

		var tweenTime:Float = 1.3;
		var saku = new FlxSprite(0, FlxG.height).loadGraphic(Paths.image('ui/disclaimer/sakudisclaimer'));
		var sakuH:Float = 400;
		if (saku.width > 0)
		{
			saku.setGraphicSize(1200);
			saku.updateHitbox();
			saku.screenCenter(X);
			sakuH = saku.height;
		}
		saku.y = FlxG.height + sakuH;
		saku.antialiasing = false;
		add(saku);
		allSprites.push(saku);
		disclaimerSprites.push(saku);

		var hearts = new FlxSprite(0, FlxG.height).loadGraphic(Paths.image('ui/disclaimer/hearts'));
		var heartsH:Float = 200;
		if (hearts.width > 0)
		{
			hearts.screenCenter(X);
			heartsH = hearts.height;
		}
		hearts.y = FlxG.height - heartsH + 5;
		hearts.alpha = 0;
		hearts.antialiasing = false;
		add(hearts);
		disclaimerSprites.push(hearts);
		allSprites.push(hearts);

		FlxTween.tween(saku, {y: FlxG.height - (sakuH * 0.8)}, tweenTime, {ease: FlxEase.elasticInOut});
		FlxTween.tween(hearts, {alpha: 1}, 0.3, {startDelay: tweenTime + 0.1, ease: FlxEase.quadIn});

		title.alpha = 0;
		bodyText.alpha = 0;
		add(bodyText);
		allTexts.push(bodyText);

		createChoiceButtons(bodyText.y + bodyText.height + 50);
		createCheckbox(enableButton.y + enableButton.height + 5);

		enableButton.alpha = 0;
		disableButton.alpha = 0;
		checkboxLabel.alpha = 0;
		checkboxBase.alpha = 0;
		checkboxCheckmark.alpha = 0;

		var startAt:Float = tweenTime + 1.4;
		FlxTween.tween(title, {alpha: 1}, 0.3, {startDelay: startAt - 0.4, ease: FlxEase.quadIn});
		FlxTween.tween(bodyText, {alpha: 1}, 0.1, {
			startDelay: startAt,
			ease: FlxEase.quadIn,
			onComplete: function(_) {
				disableInput = false;
			}
		});
		FlxTween.tween(enableButton, {alpha: 1}, 0.1, {startDelay: startAt, ease: FlxEase.quadIn});
		FlxTween.tween(disableButton, {alpha: 1}, 0.1, {startDelay: startAt, ease: FlxEase.quadIn});
		FlxTween.tween(checkboxLabel, {alpha: 1}, 0.1, {startDelay: startAt, ease: FlxEase.quadIn});
		FlxTween.tween(checkboxBase, {alpha: 1}, 0.1, {startDelay: startAt, ease: FlxEase.quadIn});
		FlxTween.tween(checkboxCheckmark, {alpha: 1}, 0.1, {startDelay: startAt, ease: FlxEase.quadIn});
	}

	private function proceedSuggestiveDisclaimer():Void
	{
		disableInput = true;
		var tweenTime:Float = 1.2;
		var easing = FlxEase.elasticInOut;

		FlxTween.tween(fadeSprite, {alpha: 1}, 0.4, {
			startDelay: tweenTime,
			ease: FlxEase.quadOut,
			onComplete: function(_) {
				proceed();
			}
		});

		FlxTween.tween(disclaimerSprites[0], {y: FlxG.height + 100}, tweenTime, {ease: easing});
		FlxTween.tween(disclaimerSprites[1], {y: FlxG.height + 100}, tweenTime, {ease: easing});
	}

	private function addTitle(label:String, y:Float, size:Int, color:FlxColor):FlxText
	{
		var title = new FlxText(0, y, FlxG.width, label);
		title.setFormat(Paths.font(DEFAULT_FONT), size, color, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		title.borderSize = 3;
		add(title);
		allTexts.push(title);
		return title;
	}

	private function createBodyText(x:Float, y:Float, width:Float, text:String, size:Int = 24, ?align:FlxTextAlign = CENTER):FlxText
	{
		var result = new FlxText(x, y, width == 0 ? FlxG.width : width, "");
		result.setFormat(Paths.font(DEFAULT_FONT), size, FlxColor.WHITE, align != null ? align : CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		result.borderSize = 2;
		if (x == 0)
			result.screenCenter(X);

		var markupFormats:Array<FlxTextFormatMarkerPair> = [
			new FlxTextFormatMarkerPair(new FlxTextFormat(COLOR_YELLOW), '<y>'),
			new FlxTextFormatMarkerPair(new FlxTextFormat(COLOR_MAGENTA), '<m>'),
			new FlxTextFormatMarkerPair(new FlxTextFormat(COLOR_RED), '<r>'),
			new FlxTextFormatMarkerPair(new FlxTextFormat(FlxColor.CYAN), '<c>'),
			new FlxTextFormatMarkerPair(new FlxTextFormat(FlxColor.LIME), '<g>')
		];

		result.applyMarkup(text, markupFormats);
		return result;
	}

	private function createCheckbox(yPos:Float):Void
	{
		checkboxVisible = true;
		checkboxChecked = false;
		checkboxY = yPos;

		checkboxLabel = new FlxText(0, checkboxY + 5, 0, "DON'T SHOW THIS DISCLAIMER AGAIN");
		checkboxLabel.setFormat(Paths.font(DEFAULT_FONT), 35, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		checkboxLabel.screenCenter(X);
		checkboxLabel.borderSize = 1.5;
		add(checkboxLabel);
		allTexts.push(checkboxLabel);

		checkboxBase = new FlxSprite(0, checkboxY).loadGraphic(Paths.image('ui/menu/circle'));
		if (checkboxBase.width > 0)
		{
			checkboxBase.setGraphicSize(24);
			checkboxBase.updateHitbox();
		}
		checkboxLabel.x += (checkboxBase.width / 2);
		checkboxBase.x = checkboxLabel.x - checkboxBase.width - 8;
		checkboxBase.y = checkboxLabel.y + (checkboxLabel.height / 2) - (checkboxBase.height / 2);
		add(checkboxBase);
		allSprites.push(checkboxBase);
		checkboxX = checkboxBase.x;

		checkboxCheckmark = new FlxSprite(0, checkboxY).loadGraphic(Paths.image('ui/menu/circleBlack'));
		if (checkboxCheckmark.width > 0)
		{
			checkboxCheckmark.setGraphicSize(24);
			checkboxCheckmark.updateHitbox();
		}
		checkboxCheckmark.x = checkboxBase.x + (checkboxBase.width / 2) - (checkboxCheckmark.width / 2);
		checkboxCheckmark.y = checkboxBase.y + (checkboxBase.height / 2) - (checkboxCheckmark.height / 2);
		checkboxCheckmark.visible = false;
		add(checkboxCheckmark);
		allSprites.push(checkboxCheckmark);

		checkboxLabelHover = new FlxText(checkboxLabel.x, checkboxLabel.y, 0, checkboxLabel.text);
		checkboxLabelHover.setFormat(Paths.font(DEFAULT_FONT), 35, FlxColor.BLACK, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.WHITE);
		checkboxLabelHover.borderSize = 1.5;
		checkboxLabelHover.alpha = 0;
		add(checkboxLabelHover);
		allTexts.push(checkboxLabelHover);

		var hx:Float = checkboxBase.x - 10;
		var hy:Float = checkboxBase.y - 10;
		var hw:Float = 32 + checkboxLabel.width + 60;
		var hh:Float = 52;
		checkboxHitbox = new FlxObject(hx, hy, Std.int(hw), Std.int(hh));
		add(checkboxHitbox);
	}

	private function createChoiceButtons(y:Float):Void
	{
		var buttonY:Float = y;

		enableButton = makeButton("KEEP ENABLED", buttonY, FlxColor.WHITE, FlxColor.BLACK);
		enableButton.screenCenter(X);

		disableButton = makeButton("DISABLE", buttonY, FlxColor.WHITE, FlxColor.BLACK);
		disableButton.screenCenter(X);

		var padding:Float = 30;
		enableButton.x -= disableButton.width - padding;
		disableButton.x = enableButton.x + enableButton.width + (disableButton.width / 2);

		enableButtonHover = makeButton(enableButton.text, buttonY, FlxColor.fromString('#9d239f'), FlxColor.WHITE);
		enableButtonHover.x = enableButton.x;
		enableButtonHover.alpha = 0;

		disableButtonHover = makeButton(disableButton.text, buttonY, FlxColor.fromString('#9d239f'), FlxColor.WHITE);
		disableButtonHover.x = disableButton.x;
		disableButtonHover.alpha = 0;

		suggestiveEnabled = true;
	}

	private function makeButton(label:String, y:Float, color:FlxColor, borderColor:FlxColor):FlxText
	{
		var btn = new FlxText(0, y, 0, label);
		btn.setFormat(Paths.font(DEFAULT_FONT), 55, color, CENTER, FlxTextBorderStyle.OUTLINE, borderColor);
		btn.borderSize = 3;
		add(btn);
		allTexts.push(btn);
		return btn;
	}

	private function createContinueText(y:Float, label:String):Void
	{
		continueText = new FlxText(0, y, FlxG.width, label);
		continueText.setFormat(Paths.font(DEFAULT_FONT), 52, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		continueText.borderSize = 2;
		add(continueText);
		allTexts.push(continueText);

		continueTextHover = new FlxText(continueText.x, continueText.y, continueText.fieldWidth, continueText.text);
		continueTextHover.setFormat(Paths.font(DEFAULT_FONT), 52, FlxColor.BLACK, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.WHITE);
		continueTextHover.borderSize = 2;
		continueTextHover.alpha = 0;
		add(continueTextHover);
		allTexts.push(continueTextHover);
	}

	private function clearUI():Void
	{
		for (text in allTexts)
		{
			if (text != null)
			{
				FlxTween.cancelTweensOf(text);
				remove(text);
				text.destroy();
			}
		}
		allTexts = new Array<FlxText>();

		for (sprite in allSprites)
		{
			if (sprite != null)
			{
				FlxTween.cancelTweensOf(sprite);
				remove(sprite);
				sprite.destroy();
			}
		}
		allSprites = new Array<FlxSprite>();
		disclaimerSprites = new Array<FlxSprite>();

		if (checkboxHitbox != null)
		{
			remove(checkboxHitbox);
			checkboxHitbox.destroy();
			checkboxHitbox = null;
		}

		checkboxBase = null;
		checkboxCheckmark = null;
		checkboxLabel = null;
		checkboxLabelHover = null;
		checkboxVisible = false;
		checkboxChecked = false;
	}

	override function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (disableInput)
			return;

		var accepted:Bool = controls.ACCEPT || FlxG.keys.justPressed.ENTER;

		if (accepted)
		{
			if (currentIndex > 0)
			{
				switch (disclaimerQueue[currentIndex - 1])
				{
					case 'general':
						proceedGeneralDisclaimer();
					case 'suggestive':
						proceedSuggestiveDisclaimer();
					default:
						proceed();
				}
			}
			return;
		}

		if (currentIndex > 0 && disclaimerQueue[currentIndex - 1] == 'suggestive')
		{
			updateSuggestiveInput();
		}

		updateCheckboxInteraction();
		updateContinueInteraction();

		if (checkboxVisible && FlxG.keys.justPressed.SPACE)
			toggleCheckbox();
	}

	private function updateSuggestiveInput():Void
	{
		if (justClicked(enableButton))
		{
			FlxG.sound.play(Paths.sound('confirmMenu'), SOUND_VOLUME);
			suggestiveEnabled = true;
			proceedSuggestiveDisclaimer();
		}
		else if (justClicked(disableButton))
		{
			FlxG.sound.play(Paths.sound('confirmMenu'), SOUND_VOLUME);
			suggestiveEnabled = false;
			proceedSuggestiveDisclaimer();
		}

		enableButtonTween = tweenButtonAlpha(enableButton, enableButtonHover, enableButtonTween);
		disableButtonTween = tweenButtonAlpha(disableButton, disableButtonHover, disableButtonTween);
	}

	private function updateCheckboxInteraction():Void
	{
		if (!checkboxVisible || checkboxLabelHover == null)
			return;

		var isHoveringCheck:Bool = isOverObject(checkboxHitbox);
		var targetAlpha:Float = isHoveringCheck ? 1.0 : 0.0;

		if (checkboxLabelHover.alpha != targetAlpha)
		{
			if (checkboxLabelTween != null)
				checkboxLabelTween.cancel();
			checkboxLabelTween = FlxTween.tween(checkboxLabelHover, {alpha: targetAlpha}, TWEEN_DURATION, {ease: FlxEase.quartOut});
		}

		if (justClicked(checkboxHitbox))
		{
			toggleCheckbox();
		}
	}

	private function toggleCheckbox():Void
	{
		checkboxChecked = !checkboxChecked;
		if (checkboxCheckmark != null)
			checkboxCheckmark.visible = checkboxChecked;
		FlxG.sound.play(Paths.sound('scrollMenu'), 0.5);
	}

	private function updateContinueInteraction():Void
	{
		if (continueText == null)
			return;

		if (justClicked(continueText))
		{
			FlxG.sound.play(Paths.sound('confirmMenu'), SOUND_VOLUME);
			if (currentIndex > 0)
			{
				switch (disclaimerQueue[currentIndex - 1])
				{
					case 'general':
						proceedGeneralDisclaimer();
					default:
						proceed();
				}
			}
			return;
		}

		continueTextHoverTween = tweenButtonAlpha(continueText, continueTextHover, continueTextHoverTween);
	}

	private function isOverObject(obj:FlxObject):Bool
	{
		if (obj == null || !obj.visible)
			return false;

		#if mobile
		for (touch in FlxG.touches.list)
		{
			if (touch.overlaps(obj))
				return true;
		}
		#end

		return FlxG.mouse.overlaps(obj);
	}

	private function justClicked(obj:FlxObject):Bool
	{
		if (obj == null || !obj.visible)
			return false;

		#if mobile
		for (touch in FlxG.touches.justStarted())
		{
			if (touch.overlaps(obj))
				return true;
		}
		#end

		return FlxG.mouse.justPressed && FlxG.mouse.overlaps(obj);
	}

	private function tweenButtonAlpha(button:FlxText, hoverButton:FlxText, currentTween:FlxTween):FlxTween
	{
		if (button == null || hoverButton == null)
			return null;

		var isOver:Bool = isOverObject(button);
		var targetAlpha:Float = isOver ? 1.0 : 0.0;

		if (hoverButton.alpha != targetAlpha)
		{
			if (currentTween != null)
				currentTween.cancel();
			return FlxTween.tween(hoverButton, {alpha: targetAlpha}, TWEEN_DURATION, {ease: FlxEase.quartOut});
		}
		return currentTween;
	}
}
