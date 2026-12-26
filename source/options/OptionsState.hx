package options;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import objects.BGSprite;
import states.MainMenuState;

enum OptionItemType
{
	CHECKBOX;
	NUMBER;
	PERCENTAGE;
	ENUM;
}

typedef OptionItemConfig =
{
	var name:String;
	var description:String;
	var id:String;
	var type:OptionItemType;
	@:optional var defaultValue:Dynamic;
	@:optional var min:Float;
	@:optional var max:Float;
	@:optional var step:Float;
	@:optional var precision:Int;
	@:optional var enumValues:Map<String, Dynamic>;
	@:optional var defaultEnumKey:String;
	@:optional var available:Bool;
}

class OptionsState extends MusicBeatState
{
	public static var onPlayState:Bool = false;

	var camMenu:FlxCamera;

	var canUpdate:Bool = false;

	var bgPath:String = "ui/menu/options/WinDOZ";
	var imagePath:String = "ui/menu/options/";
	var curAnim:String = 'anims/default';
	var curPage:String = 'options';
	var curText:String = '';
	var hasUpdatedBgSprite:Bool = false;
	var buttonPosX:Float = 72;
	var buttonOffsetY:Float = -50;
	var dozircShake:Bool = false;
	var dozircShakeIntensity:Float = 0.005;
	var hasChangedButtonPos:Bool = false;
	var isShuttingDown:Bool = false;
	var idleTimer:FlxTimer;
	var sleepStageTimer:FlxTimer;
	var shutdownTimer:FlxTimer;
	var incognitoCloseTimer:FlxTimer;
	var lastMousePos:FlxPoint;
	var canSleep:Bool = true;

	var backBgAlpha:Float = 0.4;
	var windozBg:BGSprite;
	var taskbar:FlxSprite;
	var backBg:FlxSprite;
	var introBg:FlxSprite;
	var introWindozBg:FlxSprite;
	var dozirc:FlxAnimate;
	var dozircShadow:FlxAnimate;
	var dozircCurAnimName:String = 'anims/default';
	var overlay:FlxSprite;
	var windozText:FlxText;
	var windozIntroText:FlxText;
	var signText:FlxText;
	var signArrows:FlxSprite;
	var browser:FlxSprite;
	var browserIcon:FlxSprite;
	var browserText:FlxText;
	var frontBg:FlxSprite;
	var debugText:FlxText;
	var fade:FlxSprite;
	var hasAddedOptions:Bool = false;
	var hasBuilt:Bool = false;

	var taskBarApps:Array<FlxSprite> = new Array<FlxSprite>();
	var browserOpenForApp:Int = -1;
	var appURLs:Map<Int, String> = [
		1 => "infernet.cum",
		2 => "beebay.cash",
		3 => "goredash.eat",
		4 => "atrogram.hate",
		5 => "azobe.me",
		6 => "sinsation.xxx"
	];

	var dozircTweens:Array<FlxTween> = new Array<FlxTween>();
	var browserTweens:Array<FlxTween> = new Array<FlxTween>();
	var browserY:Float = 0;
	var browserIconY:Float = 0;
	var browserTextY:Float = 0;
	var dozircX:Float = 0;
	var dozircY:Float = 0;
	var signTextY:Float = 0;
	var signArrowsY:Float = 0;

	var optionConfigs:Array<OptionItemConfig> = new Array<OptionItemConfig>();
	var optionNames:Array<String> = [
		"Preferences",
		"Controls",
		"Lag Adjustment",
		"Clear Save Data",
		"EXIT"
	];
	var optionLabels:Array<FlxText> = new Array<FlxText>();
	var curSelected:Int = 0;
	var prefItems:Array<FlxText> = new Array<FlxText>();
	var prefSelected:Int = 0;
	var prefScrollY:Float = 0;
	var prefDescText:FlxText;
	var controlsText:FlxText;
	var offsetsText:FlxText;
	var frontBgTween:FlxTween;

	public function new()
	{
		super();
		buttonPosX = FlxG.width > 1280 ? 72 : 55;
	}

	override public function create():Void
	{
		super.create();

		camMenu = new FlxCamera();
		camMenu.bgColor.alpha = 0;
		FlxG.cameras.reset(camMenu);
		FlxG.cameras.setDefaultDrawTarget(camMenu, true);

		initOptionConfigs();
		hasAddedOptions = false;
		hasUpdatedBgSprite = false;

		var customMenusFlag:Dynamic = getOptionValue("customMenus", true);
		canUpdate = (customMenusFlag == null) ? true : Std.isOfType(customMenusFlag, Bool) ? cast customMenusFlag : true;

		idleTimer = new FlxTimer();
		sleepStageTimer = new FlxTimer();
		taskBarApps = new Array<FlxSprite>();
		optionLabels = new Array<FlxText>();
		prefItems = new Array<FlxText>();

		buildSprites();

		if (windozBg != null) add(windozBg);
		if (windozText != null) add(windozText);
		if (backBg != null) add(backBg);
		if (dozirc != null) add(dozirc);
		if (dozircShadow != null) add(dozircShadow);
		if (signText != null) add(signText);
		if (signArrows != null) add(signArrows);
		if (taskbar != null) add(taskbar);
		for (app in taskBarApps)
		{
			if (app != null) add(app);
		}
		if (frontBg != null)
		{
			add(frontBg);
			frontBgTween = FlxTween.tween(frontBg, {alpha: 0}, 1, {type: PINGPONG, ease: FlxEase.quadInOut});
		}

		buildPageUI();
		createPreferences();

		if (browser != null) add(browser);
		if (browserText != null) add(browserText);
		if (browserIcon != null) add(browserIcon);
		if (overlay != null) add(overlay);

		if (introBg != null)
		{
			add(introBg);
			introBg.kill();
		}
		if (introWindozBg != null)
		{
			add(introWindozBg);
			introWindozBg.kill();
		}
		if (windozIntroText != null)
		{
			add(windozIntroText);
			windozIntroText.kill();
		}

		if (fade != null) add(fade);
		if (debugText != null) add(debugText);

		FlxG.mouse.visible = true;
		if (Paths.image('ui/menu/options/cursor') != null)
		{
			#if mobile
			FlxG.mouse.load(Paths.image('ui/menu/options/cursor'), 1.7);
			#else
			FlxG.mouse.load(Paths.image('ui/menu/options/cursor'), 1);
			#end
		}

		adjustButtons();
		setPage('options');

		if (fade != null)
		{
			fade.alpha = 1;
			FlxTween.tween(fade, {alpha: 0}, 1, {ease: FlxEase.quadOut});
		}

		var introPlayed:Dynamic = getOptionValue('optionsIntroPlayed', false);
		if (introPlayed != true)
		{
			doIntro();
		}
		else
		{
			playMenuMusic();
		}

		hasBuilt = true;
		canSleep = false;
		isShuttingDown = false;
	}

	function loadAtlasSafe(target:FlxAnimate, path:String):Bool
	{
		try
		{
			Paths.loadAnimateAtlas(target, path);
			return target != null && target.anim != null;
		}
		catch (_:Dynamic)
		{
			return false;
		}
	}

	public function buildSprites():Void
	{
		windozBg = new BGSprite(bgPath, 0, 0, 0, 0);
		if (windozBg.graphic != null) windozBg.setGraphicSize(1216);
		windozBg.scrollFactor.set(0, 0);
		windozBg.screenCenter(X);
		windozBg.cameras = [camMenu];

		taskbar = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), 100, 0xFF2d3131);
		taskbar.screenCenter(X);
		taskbar.scrollFactor.set(0, 0);
		taskbar.y = FlxG.height - 80;
		taskbar.cameras = [camMenu];
		buildApps();

		backBg = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		backBg.screenCenter();
		backBg.alpha = backBgAlpha;
		backBg.scrollFactor.set(0, 0);
		backBg.visible = false;
		backBg.cameras = [camMenu];

		introBg = new FlxSprite(0, 0);
		introBg.makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), 0xFF60dee8);
		introBg.screenCenter();
		introBg.cameras = [camMenu];

		introWindozBg = new FlxSprite(0, 0);
		if (Paths.image(bgPath) != null)
		{
			introWindozBg.loadGraphic(Paths.image(bgPath));
			introWindozBg.setGraphicSize(1320);
		}
		else
		{
			introWindozBg.makeGraphic(1320, 720, 0xFF60dee8);
		}
		introWindozBg.screenCenter();
		introWindozBg.cameras = [camMenu];

		dozirc = new FlxAnimate(0, 0);
		if (loadAtlasSafe(dozirc, 'ui/menu/options/dozirc'))
		{
			dozirc.setGraphicSize(Std.int(dozirc.width * 1));
			dozirc.anim.addBySymbol('anims/default', 'anims/default', 24);
			dozirc.anim.addBySymbol('anims/sleepy', 'anims/sleepy', 24);
			dozirc.anim.addBySymbol('anims/sleeping', 'anims/sleeping', 24);
			dozirc.anim.addBySymbol('anims/black', 'anims/black', 24);
			dozirc.anim.addBySymbol('anims/oops', 'anims/oops', 24);
			dozirc.anim.addBySymbol('anims/controls', 'anims/controls', 24);
			dozirc.anim.addBySymbol('anims/cofused', 'anims/confused', 24);
			dozirc.anim.addBySymbol('anims/confused', 'anims/confused', 24);
			dozirc.anim.addBySymbol('anims/signAlone', 'anims/signAlone', 24);
			dozirc.anim.addBySymbol('anims/signSmol', 'anims/signAlone', 24);
			dozirc.anim.addBySymbol('anims/down', 'anims/down', 24);
			dozirc.anim.addBySymbol('anims/up', 'anims/up', 24);
			dozirc.anim.addBySymbol('anims/evil', 'anims/evil', 24);
			dozirc.anim.addBySymbol('anims/cpu', 'anims/cpu', 24);
			dozirc.anim.addBySymbol('anims/gpu', 'anims/gpu', 24);
			dozirc.anim.addBySymbol('anims/glasses', 'anims/glasses', 24);
			dozirc.anim.addBySymbol('anims/pause', 'anims/pause', 24);
			dozirc.anim.addBySymbol('anims/online', 'anims/online', 24);
			dozirc.anim.addBySymbol('anims/offline', 'anims/offline', 24);
			dozirc.anim.addBySymbol('anims/low', 'anims/low', 24);
			dozirc.anim.addBySymbol('anims/glow', 'anims/glow', 24);
			dozirc.anim.addBySymbol('anims/clock', 'anims/clock', 24);
			dozirc.anim.addBySymbol('anims/booba', 'anims/clock', 24);
			dozirc.anim.addBySymbol('anims/shake', 'anims/shake', 24);
			dozirc.anim.play('anims/default', false, false);
			dozircCurAnimName = 'anims/default';
		}
		else
		{
			dozirc.makeGraphic(320, 320, 0x00000000);
		}
		dozirc.scrollFactor.set(0, 0);
		dozirc.visible = true;
		dozirc.x = FlxG.width - 930;
		dozirc.y = FlxG.height - 500 - 105;
		dozircX = dozirc.x;
		dozircY = dozirc.y;
		dozirc.updateHitbox();
		dozirc.cameras = [camMenu];
		playMenuAnim('default');

		dozircShadow = new FlxAnimate(0, 0);
		if (loadAtlasSafe(dozircShadow, 'ui/menu/options/dozirc'))
		{
			dozircShadow.setGraphicSize(Std.int(dozircShadow.width * 1));
			dozircShadow.anim.addBySymbol('anims/black', 'anims/black', 24);
			dozircShadow.anim.play('anims/black', false, false);
		}
		else
		{
			dozircShadow.makeGraphic(320, 320, 0xFF000000);
		}
		dozircShadow.scrollFactor.set(0, 0);
		dozircShadow.visible = true;
		dozircShadow.x = dozirc.x;
		dozircShadow.y = dozirc.y;
		dozircShadow.alpha = 0;
		dozircShadow.updateHitbox();
		dozircShadow.cameras = [camMenu];

		windozText = new FlxText(0, 0, 0, 'WinDOZ', 60);
		windozText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 60, 0xFFFFFFFF, CENTER);
		windozText.fieldWidth = FlxG.width;
		windozText.screenCenter(X);
		windozText.y = 560;
		windozText.cameras = [camMenu];

		windozIntroText = new FlxText(0, 0, 0, windozText.text, 60);
		windozIntroText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 60, 0xFFFFFFFF, CENTER);
		windozIntroText.fieldWidth = FlxG.width;
		windozIntroText.screenCenter(X);
		windozIntroText.y = windozText.y + 10;
		windozIntroText.cameras = [camMenu];

		signText = new FlxText(0, 0, 0, 'TEST', 1);
		signText.setFormat(Paths.font('DS-DIGIB.TTF'), 150, 0xFF7df1ef, CENTER);
		signText.scrollFactor.set(0, 0);
		signText.fieldWidth = 343;
		signText.x = dozirc.x + 280;
		signText.y = dozirc.y + 405;
		signText.visible = false;
		signTextY = signText.y;
		signText.cameras = [camMenu];

		signArrows = new FlxSprite(0, 0);
		if (Paths.getSparrowAtlas(imagePath + "anim") != null)
		{
			signArrows.frames = Paths.getSparrowAtlas(imagePath + "anim");
			signArrows.animation.addByPrefix('idle', 'shakeDisabled0', 1, true);
			signArrows.animation.addByPrefix('shake', 'shakeEnabled0', 18, true);
			signArrows.animation.addByPrefix('hazard', 'scrollBadEnabled0', 50, true);
			signArrows.animation.addByPrefix('hazard-off', 'scrollBadDisabled0', 50, true);
			signArrows.animation.play('idle');
		}
		else
		{
			signArrows.makeGraphic(64, 64, 0xFF7df1ef);
		}
		signArrows.x = signText.x + (signText.fieldWidth / 2) - (signArrows.width / 2);
		signArrows.y = signText.y - 120;
		signArrows.scrollFactor.set(0, 0);
		signArrows.updateHitbox();
		signArrows.visible = false;
		signArrowsY = signArrows.y;
		signArrows.cameras = [camMenu];

		browser = new FlxSprite(0, 0);
		if (Paths.getSparrowAtlas(imagePath + "browser") != null)
		{
			browser.frames = Paths.getSparrowAtlas(imagePath + "browser");
			browser.animation.addByPrefix('normal', '1', 1, true);
			browser.animation.addByPrefix('incognito', '2', 1, true);
			browser.animation.play('normal');
			browser.setGraphicSize(896);
		}
		else
		{
			browser.makeGraphic(896, 512, 0xFFe6eef5);
		}
		browser.scrollFactor.set(0, 0);
		browser.screenCenter();
		browser.y -= 20;
		browser.visible = false;
		browserY = browser.y;
		browser.cameras = [camMenu];

		browserIcon = new FlxSprite(0, 0);
		if (Paths.getSparrowAtlas(imagePath + "browserIcon") != null)
		{
			browserIcon.frames = Paths.getSparrowAtlas(imagePath + "browserIcon");
			browserIcon.animation.addByPrefix('idle', 'idle0', 3, true);
			browserIcon.animation.addByPrefix('hover', 'mouse0', 3, false);
			browserIcon.animation.play('idle');
		}
		else
		{
			browserIcon.makeGraphic(48, 48, 0xFFcc3333);
		}
		browserIcon.x = browser.x + browser.width - (browserIcon.width * 0.65);
		browserIcon.y = browser.y - 13;
		browserIcon.scrollFactor.set(0, 0);
		browserIcon.updateHitbox();
		browserIcon.visible = false;
		browserIconY = browserIcon.y;
		browserIcon.cameras = [camMenu];

		browserText = new FlxText(0, 0, 0, 'youtube.com/@super_eric', 1);
		browserText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 30, 0xFFFFFFFF, LEFT);
		browserText.scrollFactor.set(0, 0);
		browserText.fieldWidth = browser.width - 100;
		browserText.x = browser.x + 90;
		browserText.y = browser.y + 18;
		browserText.visible = false;
		browserTextY = browserText.y;
		browserText.cameras = [camMenu];

		frontBg = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		frontBg.screenCenter();
		frontBg.alpha = 0.15;
		frontBg.scrollFactor.set(0, 0);
		frontBg.cameras = [camMenu];

		fade = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		fade.screenCenter();
		fade.alpha = 0;
		fade.scrollFactor.set(0, 0);
		fade.cameras = [camMenu];

		overlay = new FlxSprite(0, 0);
		if (Paths.image(imagePath + "overlay") != null)
		{
			overlay.loadGraphic(Paths.image(imagePath + "overlay"));
			overlay.setGraphicSize(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.09));
		}
		else
		{
			overlay.makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.09), 0x00000000);
		}
		overlay.scrollFactor.set(0, 0);
		overlay.visible = true;
		overlay.screenCenter();
		overlay.cameras = [camMenu];

		lastMousePos = FlxPoint.get(FlxG.mouse.screenX, FlxG.mouse.screenY);
	}

		function doIntro():Void
	{
		var delay:Float = 1.5;
		var easeType = FlxEase.quadInOut;

		if (introBg != null && !introBg.alive) introBg.revive();
		if (introWindozBg != null && !introWindozBg.alive) introWindozBg.revive();
		if (windozIntroText != null && !windozIntroText.alive) windozIntroText.revive();

		FlxG.mouse.visible = false;
		setOptionValue('optionsIntroPlayed', true);
		if (FlxG.sound.music != null) FlxG.sound.music.stop();
		playSoundSafe('menus/boot', 1);

		if (introWindozBg != null)
		{
			FlxTween.tween(introWindozBg, {alpha: 0}, 1, {
				startDelay: delay,
				ease: easeType,
				onComplete: function(_:FlxTween) {
					playMenuMusic();
					FlxG.mouse.visible = true;
					introWindozBg.kill();
				}
			});
		}
		if (introBg != null)
		{
			FlxTween.tween(introBg, {alpha: 0}, 1, {
				startDelay: delay,
				ease: easeType,
				onComplete: function(_:FlxTween) {
					introBg.kill();
				}
			});
		}
		if (windozIntroText != null)
		{
			FlxTween.tween(windozIntroText, {alpha: 0}, 1, {
				startDelay: delay,
				ease: easeType,
				onComplete: function(_:FlxTween) {
					windozIntroText.kill();
				}
			});
		}
	}

	function createPreferences():Void
	{
		if (hasAddedOptions) return;
		hasAddedOptions = true;

		for (item in prefItems)
		{
			if (item != null)
			{
				remove(item);
				item.destroy();
			}
		}
		prefItems = new Array<FlxText>();

		for (i in 0...optionConfigs.length)
		{
			var option = optionConfigs[i];
			var txt:FlxText = new FlxText(buttonPosX, 110 + i * 44, 560, formatOptionText(option), 24);
			txt.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 24, 0xFFFFFFFF, LEFT, OUTLINE, 0xFF000000);
			txt.borderSize = 2;
			txt.scrollFactor.set(0, 0);
			txt.visible = false;
			txt.cameras = [camMenu];
			add(txt);
			prefItems.push(txt);
		}
	}

	function formatOptionText(option:OptionItemConfig):String
	{
		if (option.id == "prefsTitle") return "=== " + option.name + " ===";
		var val:Dynamic = getOptionValue(option.id, option.defaultValue);
		switch (option.type)
		{
			case CHECKBOX:
				return option.name + ": " + ((val == true) ? "[ON]" : "[OFF]");
			case NUMBER:
				return option.name + ": " + Std.string(val);
			case PERCENTAGE:
				return option.name + ": " + Std.string(val) + "%";
			case ENUM:
				return option.name + ": < " + Std.string(val != null ? val : option.defaultEnumKey) + " >";
		}
	}

	function toggleOrCycleOption(index:Int):Void
	{
		if (index < 0 || index >= optionConfigs.length) return;
		var option = optionConfigs[index];
		if (option.id == "prefsTitle") return;

		var curVal:Dynamic = getOptionValue(option.id, option.defaultValue);
		switch (option.type)
		{
			case CHECKBOX:
				var nextBool:Bool = !(curVal == true);
				setOptionValue(option.id, nextBool);
				if (option.id == "customMenus" && !nextBool) FlxG.mouse.visible = false;
			case NUMBER:
				var step:Float = option.step != null ? option.step : 5;
				var minV:Float = option.min != null ? option.min : -700;
				var maxV:Float = option.max != null ? option.max : 700;
				var nextNum:Float = (curVal != null ? Std.parseFloat(Std.string(curVal)) : 0) + step;
				if (nextNum > maxV) nextNum = minV;
				setOptionValue(option.id, nextNum);
			case PERCENTAGE:
				var stepP:Int = 10;
				var maxP:Int = option.max != null ? Std.int(option.max) : 100;
				var nextPct:Int = (curVal != null ? Std.int(curVal) : 0) + stepP;
				if (nextPct > maxP) nextPct = 0;
				setOptionValue(option.id, nextPct);
			case ENUM:
				if (option.enumValues != null)
				{
					var keys:Array<String> = new Array<String>();
					for (k in option.enumValues.keys()) keys.push(k);
					if (keys.length > 0)
					{
						var curKey:String = Std.string(curVal != null ? curVal : option.defaultEnumKey);
						var idx:Int = keys.indexOf(curKey);
						var nextKey:String = keys[(idx + 1) % keys.length];
						var nextVal:Dynamic = option.enumValues.get(nextKey);
						setOptionValue(option.id, nextVal);
					}
				}
		}

		if (index < prefItems.length && prefItems[index] != null)
		{
			prefItems[index].text = formatOptionText(option);
		}
		playSoundSafe('menus/click');
	}

	function playMenuMusic():Void
	{
		var shouldFadeIn:Bool = (FlxG.sound.music == null);
		FlxG.sound.playMusic(Paths.music('optionsMenu'), 0.0, false);
		if (FlxG.sound.music != null && shouldFadeIn) FlxG.sound.music.fadeIn(4.0, 0.0, 1.0);
		canSleep = true;
		resetIdleTimer();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!hasBuilt || !canUpdate) return;

		#if android
		if (FlxG.android.justReleased.BACK && !isShuttingDown)
		{
			if (curPage != 'options')
			{
				setPage('options');
				playSoundSafe('chartingSounds/exitWindow');
				return;
			}
			else if (browserOpenForApp != -1)
			{
				closeBrowser();
				return;
			}
			else
			{
				triggerShutdown();
				return;
			}
		}
		#end

		var touchJustStarted:Bool = false;
		#if mobile
		for (touch in FlxG.touches.justStarted())
		{
			touchJustStarted = true;
			resetIdleTimer();
			handleTouchInput(touch.x, touch.y);
		}
		#end

		var currentMouseX:Float = FlxG.mouse.x;
		var currentMouseY:Float = FlxG.mouse.y;
		if (lastMousePos == null) lastMousePos = FlxPoint.get(currentMouseX, currentMouseY);

		var dx:Float = currentMouseX - lastMousePos.x;
		var dy:Float = currentMouseY - lastMousePos.y;
		var mouseDist:Float = Math.sqrt(dx * dx + dy * dy);

		if (FlxG.mouse.justMoved && !touchJustStarted)
		{
			if (mouseDist > 5) resetIdleTimer();
			lastMousePos.set(currentMouseX, currentMouseY);
		}

		if (!hasUpdatedBgSprite)
		{
			hasUpdatedBgSprite = true;
			if (windozBg != null) windozBg.shader = null;
		}

		var settingsApp = taskBarApps.length > 7 ? taskBarApps[7] : null;
		if (curPage == 'options')
		{
			if (!isShuttingDown)
			{
				canSleep = true;
				handleOptionsPage();
			}
		}
		else if (curPage == 'preferences')
		{
			if (settingsApp != null && settingsApp.animation.getByName('press') != null) settingsApp.animation.play('press');
			isShuttingDown = false;
			canSleep = false;
			handlePreferencesPage();
		}
		else if (curPage == 'controls')
		{
			if (settingsApp != null && settingsApp.animation.getByName('press') != null) settingsApp.animation.play('press');
			isShuttingDown = false;
			canSleep = false;
			handleControlsPage();
		}
		else if (curPage == 'offsets')
		{
			if (settingsApp != null && settingsApp.animation.getByName('press') != null) settingsApp.animation.play('press');
			isShuttingDown = false;
			canSleep = false;
			handleOffsetsPage();
		}
		else
		{
			if (dozirc != null)
			{
				canSleep = true;
				playMenuAnim('default');
			}
		}

		if (dozircShake && dozirc != null)
		{
			dozirc.x = dozircX + FlxG.random.float(-1, 1) * dozircShakeIntensity * 1200;
			dozirc.y = dozircY + FlxG.random.float(-1, 1) * dozircShakeIntensity * 1200;
		}
	}

	#if mobile
	function handleTouchInput(touchX:Float, touchY:Float):Void
	{
		if (curPage == 'options')
		{
			for (i in 0...optionLabels.length)
			{
				var lbl = optionLabels[i];
				if (lbl != null && lbl.visible && touchX >= lbl.x && touchX <= lbl.x + lbl.width && touchY >= lbl.y && touchY <= lbl.y + lbl.height)
				{
					curSelected = i;
					activateOption(optionNames[i]);
					return;
				}
			}
		}
		else if (curPage == 'preferences')
		{
			for (i in 0...prefItems.length)
			{
				var item = prefItems[i];
				if (item != null && item.visible && touchX >= item.x && touchX <= item.x + item.width && touchY >= item.y && touchY <= item.y + item.height)
				{
					prefSelected = i;
					toggleOrCycleOption(i);
					return;
				}
			}
		}
	}
	#end

	function activateOption(name:String):Void
	{
		playSoundSafe('menus/click');
		switch (name.toUpperCase())
		{
			case 'PREFERENCES':
				setPage('preferences');
			case 'CONTROLS':
				setPage('controls');
			case 'LAG ADJUSTMENT':
				setPage('offsets');
			case 'CLEAR SAVE DATA':
				FlxG.save.data.customOptions = null;
				FlxG.save.flush();
				initOptionConfigs();
				hasAddedOptions = false;
				createPreferences();
			case 'EXIT':
				triggerShutdown();
		}
	}

	function triggerShutdown():Void
	{
		if (isShuttingDown) return;
		isShuttingDown = true;
		playAnimIfDifferent('anims/signAlone', true);
		if (signText != null)
		{
			signText.visible = true;
			signText.text = "BYE";
		}
		if (FlxG.sound.music != null) FlxG.sound.music.fadeOut(1.0);

		if (shutdownTimer != null) shutdownTimer.cancel();
		shutdownTimer = new FlxTimer().start(1.0, function(_:FlxTimer) {
			if (!isShuttingDown) return;
			cancelTweens();
			taskBarApps = new Array<FlxSprite>();
			FlxG.keys.enabled = false;
			FlxG.mouse.visible = false;
			MusicBeatState.switchState(new MainMenuState());
		});

		if (fade != null)
		{
			FlxTween.tween(fade, {alpha: 1}, 0.2, {
				startDelay: 0.8,
				ease: FlxEase.quadInOut,
				onComplete: function(_:FlxTween) {
					if (!isShuttingDown && fade != null) fade.alpha = 0;
				}
			});
		}
	}

	function handleOptionsPage():Void
	{
		if (backBg != null)
		{
			backBg.visible = false;
			backBg.alpha = backBgAlpha;
		}

		if (controls.UI_UP_P)
		{
			curSelected--;
			if (curSelected < 0) curSelected = optionNames.length - 2;
			playSoundSafe('menus/scrollMenu');
		}
		if (controls.UI_DOWN_P)
		{
			curSelected++;
			if (curSelected >= optionNames.length - 1) curSelected = 0;
			playSoundSafe('menus/scrollMenu');
		}
		if (controls.ACCEPT)
		{
			activateOption(optionNames[curSelected]);
		}

		for (i in 0...optionLabels.length)
		{
			var lbl = optionLabels[i];
			if (lbl != null)
			{
				lbl.color = (i == curSelected) ? 0xFF7df1ef : 0xFFFFFFFF;
			}
		}

		var itemName:String = optionNames[curSelected];
		if (debugText != null) debugText.text = 'OPTIONS: ' + itemName;

		FlxG.camera.follow(null);
		FlxG.camera.scroll.set(0, 0);

		playMenuAnim(itemName);

		var justPressed:Bool = FlxG.mouse.justPressed;
		var justReleased:Bool = FlxG.mouse.justReleased;

		for (i in 0...taskBarApps.length)
		{
			var app = taskBarApps[i];
			if (app == null) continue;

			var isBrowserOpen:Bool = (browserOpenForApp == i);
			var isOverlapping:Bool = app.overlapsPoint(FlxG.mouse.getWorldPosition(camMenu), true, camMenu);

			if (isOverlapping)
			{
				if (justPressed)
				{
					if (i == 0) playSoundSafe("chartingSounds/noteLay");
					if (isBrowserOpen)
					{
						closeBrowser();
					}
					else
					{
						closeBrowser();
						openBrowser(i);
					}
					if (i == 0 && !isShuttingDown)
					{
						triggerShutdown();
					}
				}

				if (isBrowserOpen)
				{
					if (app.animation.curAnim == null || app.animation.curAnim.name != 'press')
					{
						if (app.animation.getByName('press') != null) app.animation.play('press', false);
					}
				}
				else
				{
					if (i == 0 && isShuttingDown)
					{
						if (app.animation.getByName('press') != null) app.animation.play('press', false);
						app.color = 0xFF266ca2;
						continue;
					}
					if (app.animation.curAnim == null || (app.animation.curAnim.name != 'hover' && app.animation.curAnim.name != 'press'))
					{
						if (app.animation.getByName('hover') != null) app.animation.play('hover', false);
						if (i == 0) app.color = 0xFF266ca2;
					}
				}
			}
			else
			{
				if (isBrowserOpen)
				{
					if (app.animation.curAnim == null || app.animation.curAnim.name != 'press')
					{
						if (app.animation.getByName('press') != null) app.animation.play('press', false);
					}
				}
				else
				{
					if (app.animation.curAnim == null || app.animation.curAnim.name != 'idle')
					{
						if (app.animation.getByName('idle') != null) app.animation.play('idle', false);
						if (i == 0) app.color = 0xFFFFFFFF;
					}
					if (i == 7 && app.animation.getByName('hover') != null)
					{
						app.animation.play('hover', false);
					}
				}
			}
		}

		if (browserIcon != null)
		{
			var isOverlappingIcon:Bool = browserIcon.overlapsPoint(FlxG.mouse.getWorldPosition(camMenu), true, camMenu);
			if (isOverlappingIcon)
			{
				if (justPressed)
				{
					playSoundSafe("chartingSounds/exitWindow");
					closeBrowser();
				}
				if (browserIcon.animation.curAnim == null || browserIcon.animation.curAnim.name != 'hover')
				{
					if (browserIcon.animation.getByName('hover') != null) browserIcon.animation.play('hover', false);
				}
			}
			else
			{
				if (browserIcon.animation.curAnim == null || browserIcon.animation.curAnim.name != 'idle')
				{
					if (browserIcon.animation.getByName('idle') != null) browserIcon.animation.play('idle', false);
				}
			}
		}

		if (justPressed) playSoundSafe("menus/click");
		if (justReleased) {}
	}

	function adjustButtons():Void
	{
		for (i in 0...optionLabels.length)
		{
			var lbl = optionLabels[i];
			if (lbl != null)
			{
				lbl.y += buttonOffsetY;
				lbl.x = buttonPosX;
			}
		}
		hasChangedButtonPos = true;
	}

	function handlePreferencesPage():Void
	{
		closeBrowser();
		if (backBg != null)
		{
			backBg.visible = true;
			backBg.alpha = backBgAlpha;
		}

		if (controls.UI_UP_P)
		{
			prefSelected--;
			if (prefSelected < 0) prefSelected = optionConfigs.length - 1;
			playSoundSafe('menus/scrollMenu');
		}
		if (controls.UI_DOWN_P)
		{
			prefSelected++;
			if (prefSelected >= optionConfigs.length) prefSelected = 0;
			playSoundSafe('menus/scrollMenu');
		}
		if (controls.ACCEPT || controls.UI_RIGHT_P)
		{
			toggleOrCycleOption(prefSelected);
		}
		if (controls.BACK)
		{
			setPage('options');
			return;
		}

		var targetScroll:Float = Math.max(0, (prefSelected - 4) * 44);
		prefScrollY = FlxMath.lerp(prefScrollY, targetScroll, 0.2);

		for (i in 0...prefItems.length)
		{
			var item = prefItems[i];
			if (item != null)
			{
				item.y = 110 + i * 44 - prefScrollY;
				item.visible = (item.y > 70 && item.y < FlxG.height - 200);
				if (i == 0)
				{
					item.alpha = 0.8;
					item.color = 0xFF7df1ef;
				}
				else
				{
					item.color = (i == prefSelected) ? 0xFF7df1ef : 0xFFFFFFFF;
				}
			}
		}

		var opt = optionConfigs[prefSelected];
		if (opt != null)
		{
			if (prefDescText != null) prefDescText.text = opt.description != null ? opt.description : '';
			if (debugText != null) debugText.text = 'PREFS: ' + opt.name;

			if (opt.name != curAnim)
			{
				if (dozircShadow != null) dozircShadow.alpha = 0;
				if (signText != null) signText.visible = false;
				if (signArrows != null) signArrows.visible = false;
				playPreferencesAnim(opt.name);
			}
		}
	}

	function handleControlsPage():Void
	{
		closeBrowser();
		if (controls.BACK)
		{
			setPage('options');
			return;
		}
		if (backBg != null)
		{
			backBg.visible = true;
			backBg.alpha = backBgAlpha + 0.3;
		}
		if (dozirc != null && curAnim != 'controls-page')
		{
			if (dozircShadow != null) dozircShadow.alpha = 0.6;
			if (signText != null) signText.visible = false;
			curAnim = 'controls-page';
			playDozircAnim('anims/controls', false, false, true);
		}
		if (debugText != null) debugText.text = 'CONTROLS PAGE';
	}

	function handleOffsetsPage():Void
	{
		closeBrowser();
		if (controls.BACK)
		{
			setPage('options');
			return;
		}
		if (dozirc != null && curAnim != 'offsets-page')
		{
			if (dozircShadow != null) dozircShadow.alpha = 0;
			if (signText != null) signText.visible = false;
			curAnim = 'offsets-page';
			playDozircAnim('anims/confused', false, false, true);
		}
		if (debugText != null) debugText.text = 'OFFSET PAGE';
	}

	function playMenuAnim(name:String):Void
	{
		if (dozirc == null) return;

		var nameUpper:String = name.toUpperCase();
		var animName:String = 'anims/default';

		switch (nameUpper)
		{
			case 'CONTROLS':
				animName = 'anims/controls';
			case 'LAG ADJUSTMENT':
				animName = 'anims/confused';
			case 'EXIT':
				animName = 'anims/signAlone';
				if (signText != null)
				{
					signText.visible = true;
					signText.text = "BYE";
				}
			case 'CLEAR SAVE DATA':
				animName = 'anims/signAlone';
				if (signText != null)
				{
					signText.visible = true;
					signText.text = "DEL";
				}
		}

		playAnimIfDifferent(animName, true);
	}

	function playPreferencesAnim(itemName:String):Void
	{
		if (dozirc == null || dozircShadow == null) return;
		var nameUpper:String = itemName.toUpperCase();
		var animName:String = 'anims/default';
		var doesTextChangeBop:Bool = true;

		var currentID:String = "";
		for (opt in optionConfigs)
		{
			if (opt.name.toUpperCase() == nameUpper)
			{
				currentID = opt.id;
				break;
			}
		}

		if (nameUpper == 'DOWNSCROLL') animName = ClientPrefs.data.downScroll ? 'anims/down' : 'anims/up';
		else if (nameUpper == 'FLASHING LIGHTS' && ClientPrefs.data.flashing) animName = 'anims/glasses';
		else if (nameUpper == 'FPS')
		{
			doesTextChangeBop = false;
			animName = 'anims/signAlone';
			if (signText != null)
			{
				signText.visible = true;
				signText.text = Std.string(ClientPrefs.data.framerate);
			}
		}
		else if (currentID == 'mechanics') animName = (getOptionValue("mechanics", true) == true) ? 'anims/online' : 'anims/offline';
		else if (currentID == 'shaders') animName = (getOptionValue("shaders", true) == true) ? 'anims/glow' : 'anims/low';
		else if (currentID == 'shake' && getOptionValue("shake", true) == true) animName = 'anims/shake';
		else if (currentID == 'songLength') animName = (getOptionValue("songLength", true) == true) ? 'anims/booba' : 'anims/clock';
		else if (currentID == 'suggestive' && getOptionValue("suggestive", true) == true) animName = 'anims/oops';
		else if (currentID == 'modcharts')
		{
			animName = 'anims/signAlone';
			if (signArrows != null)
			{
				signArrows.visible = true;
				if (getOptionValue("modcharts", true) == true)
				{
					if (signArrows.animation.getByName("shake") != null) signArrows.animation.play("shake");
				}
				else if (signArrows.animation.getByName("idle") != null) signArrows.animation.play("idle");
			}
		}
		else if (currentID == 'notesTransform')
		{
			animName = 'anims/signAlone';
			if (signArrows != null)
			{
				signArrows.visible = true;
				if (getOptionValue("notesTransform", false) == true)
				{
					if (signArrows.animation.getByName("hazard-off") != null) signArrows.animation.play("hazard-off");
				}
				else if (signArrows.animation.getByName("hazard") != null) signArrows.animation.play("hazard");
			}
		}

		playAnimIfDifferent(animName, doesTextChangeBop);
		if (dozircShake)
		{
			dozircShakeIntensity = ClientPrefs.data.flashing ? 0.005 : 0.0012;
		}
	}

	function playAnimIfDifferent(animName:String, doesTextChangeBop:Bool = true):Void
	{
		if (dozirc == null || signText == null) return;

		if (animName != curAnim || signText.text != curText)
		{
			resetIdleTimer();
			if (dozircShake)
			{
				dozircShake = false;
			}
			dozirc.x = dozircX;
			if (dozircShadow != null) dozircShadow.alpha = 0;
			if (signText != null) signText.visible = false;
			if (doesTextChangeBop == true) tweenDozirc();
			curAnim = animName;
			curText = signText.text;
			playDozircAnim(animName, false, false, true);

			var defaultOffsetX:Float = 83;
			switch (animName)
			{
				case 'anims/default':
					if (signArrows != null) signArrows.visible = false;
				case 'anims/pause':
					dozirc.x = dozircX + defaultOffsetX + 9;
				case 'anims/cpu':
					dozirc.x = dozircX + defaultOffsetX + 50;
				case 'anims/gpu':
					dozirc.x = dozircX + defaultOffsetX + 74;
				case 'anims/glow':
					dozirc.x = dozircX + defaultOffsetX + 207;
				case 'anims/shake':
					dozircShake = true;
			}
		}
	}

	function playDozircAnim(animName:String, force:Bool = false, reverse:Bool = false, loop:Bool = false):Void
	{
		if (dozirc == null) return;
		dozircCurAnimName = animName;
		if (dozirc.anim != null)
		{
			dozirc.anim.play(animName, force, reverse);
		}
	}

	function tweenDozirc():Void
	{
		if (dozirc == null || dozircShadow == null) return;
		cancelTweens();

		var targetY:Float = 10;
		var time:Float = 0.05;
		dozirc.y = dozircY;
		dozircShadow.y = dozircY;
		if (signText != null) signText.y = signTextY;

				var objects:Array<FlxSprite> = [dozirc, dozircShadow, signText, signArrows];
		var ogPositions:Array<Float> = [dozircY, dozircY, signTextY, signArrowsY];
		for (i in 0...objects.length)
		{
			var obj = objects[i];
			if (obj == null) continue;
			var baseY = ogPositions[i];
			dozircTweens.push(
				FlxTween.tween(obj, {y: baseY + targetY}, time, {
					ease: FlxEase.quartOut,
					onComplete: function(_:FlxTween) {
						dozircTweens.push(
							FlxTween.tween(obj, {y: baseY}, time, {
								ease: FlxEase.quadOut
							})
						);
					}
				})
			);
		}
	}

	function tweenBrowser():Void
	{
		if (browser == null) return;
		cancelTweens();

		var targetY:Float = 3;
		var time:Float = 0.03;
		browser.y -= targetY;
		var objects:Array<FlxSprite> = [browser, browserIcon, browserText];
		var ogPositions:Array<Float> = [browserY, browserIconY, browserTextY];
		for (i in 0...objects.length)
		{
			var obj = objects[i];
			if (obj == null) continue;
			var baseY = ogPositions[i];
			browserTweens.push(
				FlxTween.tween(obj, {y: baseY + targetY}, time, {
					ease: FlxEase.quartOut,
					onComplete: function(_:FlxTween) {
						browserTweens.push(
							FlxTween.tween(obj, {y: baseY}, time, {
								ease: FlxEase.quadOut
							})
						);
					}
				})
			);
		}
	}

	function cancelTweens():Void
	{
		for (tween in dozircTweens)
		{
			if (tween != null) tween.cancel();
		}
		dozircTweens = new Array<FlxTween>();
		for (tween in browserTweens)
		{
			if (tween != null) tween.cancel();
		}
		browserTweens = new Array<FlxTween>();
	}

	function resetIdleTimer():Void
	{
		if (idleTimer != null) idleTimer.cancel();
		if (sleepStageTimer != null) sleepStageTimer.cancel();

		if (dozircCurAnimName == 'anims/sleepy' || dozircCurAnimName == 'anims/sleeping')
		{
			playDozircAnim('anims/default', true, false, true);
		}

		if (idleTimer != null)
		{
			idleTimer.start(5, function(_:FlxTimer) {
				dozircSleep();
			});
		}
	}

	function dozircSleep():Void
	{
		if (curAnim != 'anims/default' || !canSleep || browserOpenForApp == 6)
		{
			resetIdleTimer();
			return;
		}

		switch (dozircCurAnimName)
		{
			case 'anims/sleepy':
				playDozircAnim('anims/sleeping', true, false, true);
			default:
				playDozircAnim('anims/sleepy', true, false, true);
				if (sleepStageTimer != null)
				{
					sleepStageTimer.start(3, function(_:FlxTimer) {
						dozircSleep();
					});
				}
		}
	}

	function loadDebugElements():Void
	{
		if (debugText != null) return;

		debugText = new FlxText(0, 0, 0, '', 30);
		debugText.setFormat(Paths.font('vcr.ttf'), 30, 0xFFFFFFFF, CENTER, OUTLINE, 0xFF000000);
		debugText.borderSize = 3;
		debugText.fieldWidth = FlxG.width;
		debugText.screenCenter(X);
		debugText.y = 670;
		debugText.scrollFactor.set(0, 0);
		debugText.visible = true;
		debugText.cameras = [camMenu];
	}

	function initOptionConfigs():Void
	{
		optionConfigs = [
			{
				name: "Preferences",
				description: "Custom menu and gameplay settings",
				id: "prefsTitle",
				type: OptionItemType.ENUM,
				enumValues: [" " => null],
				defaultEnumKey: " "
			},
			{
				id: "language",
				type: OptionItemType.ENUM,
				name: "Language",
				description: "Select menu language",
				enumValues: [
					"en_US" => "en_US",
					"pt_BR" => "pt_BR",
					"es_ES" => "es_ES",
					"it_IT" => "it_IT"
				],
				defaultValue: getOptionValue("language", "en_US"),
				defaultEnumKey: Std.string(getOptionValue("language", "en_US"))
			},
			{
				id: "modcharts",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Modcharts",
				description: "Enable or disable camera and note modcharts"
			},
			{
				id: "mechanics",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Mechanics",
				description: "Enable or disable custom song mechanics"
			},
			{
				id: "shaders",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Shaders",
				description: "Enable or disable screen shaders"
			},
			{
				id: "shake",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Shake",
				description: "Enable or disable menu and song shake effects"
			},
			{
				id: "songLength",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Song Timer",
				description: "Show or hide song progress timer"
			},
			{
				id: "suggestive",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Suggestive Content",
				description: "Toggle suggestive visuals in menus"
			},
			{
				id: "comboOffY",
				type: OptionItemType.NUMBER,
				defaultValue: 0,
				min: -50,
				max: 600,
				step: 5,
				precision: 2,
				name: "Combo Offset Y",
				description: "Vertical offset for combo popups"
			},
			{
				id: "comboOffX",
				type: OptionItemType.NUMBER,
				defaultValue: 0,
				min: -700,
				max: 700,
				step: 5,
				precision: 2,
				name: "Combo Offset X",
				description: "Horizontal offset for combo popups"
			},
			{
				id: "customMenus",
				type: OptionItemType.CHECKBOX,
				defaultValue: true,
				name: "Custom Menus",
				description: "Use custom WinDOZ options interface"
			}
		];
	}

	function ensureOptionsMap():Map<String, Dynamic>
	{
		if (FlxG.save.data.customOptions == null)
		{
			FlxG.save.data.customOptions = new Map<String, Dynamic>();
		}
		return cast FlxG.save.data.customOptions;
	}

	function getOptionValue(key:String, defaultValue:Dynamic):Dynamic
	{
		var map = ensureOptionsMap();
		return map.exists(key) ? map.get(key) : defaultValue;
	}

	function setOptionValue(key:String, value:Dynamic):Void
	{
		var map = ensureOptionsMap();
		map.set(key, value);
		FlxG.save.flush();
	}

	function playSoundSafe(key:String, volume:Float = 1.0):Void
	{
		var sound = Paths.sound(key);
		if (sound != null)
		{
			FlxG.sound.play(sound, volume);
		}
	}

	override public function destroy():Void
	{
		cancelTweens();
		if (frontBgTween != null) frontBgTween.cancel();
		if (idleTimer != null) idleTimer.cancel();
		if (sleepStageTimer != null) sleepStageTimer.cancel();
		if (shutdownTimer != null) shutdownTimer.cancel();
		if (incognitoCloseTimer != null) incognitoCloseTimer.cancel();
		if (lastMousePos != null) lastMousePos.put();
		super.destroy();
	}
}

