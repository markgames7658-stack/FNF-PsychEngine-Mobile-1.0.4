package options;

import states.MainMenuState;
import backend.StageData;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

class OptionsState extends MusicBeatState
{
	var options:Array<String> = [
		'Note Colors',
		'Controls',
		'Adjust Delay and Combo',
		'Graphics',
		'Visuals',
		'Gameplay'
		#if TRANSLATIONS_ALLOWED , 'Language' #end
	];
	private var grpOptions:FlxTypedGroup<Alphabet>;
	private static var curSelected:Int = 0;
	public static var menuBG:FlxSprite;
	public static var onPlayState:Bool = false;

	var bgPath:String = "ui/menu/options/WinDOZ";
	var imagePath:String = "ui/menu/options/";
	var curAnim:String = '';
	var curText:String = '';
	var buttonPosX:Float = 55;
	var isShuttingDown:Bool = false;
	var canSleep:Bool = true;
	var idleTimer:FlxTimer;

	var windozBg:FlxSprite;
	var taskbar:FlxSprite;
	var backBg:FlxSprite;
	var dozirc:FlxAnimate;
	var overlay:FlxSprite;
	var windozText:FlxText;
	var signText:FlxText;
	var browser:FlxSprite;
	var browserIcon:FlxSprite;
	var browserText:FlxText;
	var frontBg:FlxSprite;
	var fade:FlxSprite;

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

	var selectorLeft:Alphabet;
	var selectorRight:Alphabet;

	override function create()
	{
		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end

		if (FlxG.width > 1280) buttonPosX = 72;
		idleTimer = new FlxTimer();

		var bg:FlxSprite = new FlxSprite().makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), 0xFF60dee8);
		bg.scrollFactor.set(0, 0);
		bg.screenCenter();
		add(bg);

		windozBg = new FlxSprite(0, 0).loadGraphic(Paths.image(bgPath));
		windozBg.setGraphicSize(1216);
		windozBg.updateHitbox();
		windozBg.scrollFactor.set(0, 0);
		windozBg.screenCenter(X);
		add(windozBg);

		windozText = new FlxText(0, 560, FlxG.width, 'WinDOZ', 60);
		windozText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 60, 0xFFFFFFFF, CENTER);
		windozText.scrollFactor.set(0, 0);
		windozText.screenCenter(X);
		add(windozText);

		backBg = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		backBg.screenCenter();
		backBg.alpha = 0.4;
		backBg.scrollFactor.set(0, 0);
		backBg.visible = false;
		add(backBg);

		dozirc = new FlxAnimate(0, 0);
		Paths.loadAnimateAtlas(dozirc, 'ui/menu/options/dozirc');
		var animList:Array<String> = [
			'anims/default', 'anims/sleepy', 'anims/sleeping', 'anims/black',
			'anims/oops', 'anims/controls', 'anims/confused', 'anims/signAlone',
			'anims/down', 'anims/up', 'anims/evil', 'anims/cpu', 'anims/gpu',
			'anims/glasses', 'anims/pause', 'anims/online', 'anims/offline',
			'anims/low', 'anims/glow', 'anims/clock', 'anims/shake'
		];
		for (a in animList)
			dozirc.anim.addBySymbol(a, a, 24, true);
		dozirc.anim.play('anims/default', true);
		dozirc.scrollFactor.set(0, 0);
		dozirc.x = FlxG.width - 930;
		dozirc.y = FlxG.height - 605;
		dozircX = dozirc.x;
		dozircY = dozirc.y;
		dozirc.updateHitbox();
		add(dozirc);

		signText = new FlxText(dozirc.x + 280, dozirc.y + 405, 343, '', 150);
		signText.setFormat(Paths.font('DS-DIGIB.TTF'), 150, 0xFF7df1ef, CENTER);
		signText.scrollFactor.set(0, 0);
		signText.visible = false;
		signTextY = signText.y;
		add(signText);

		taskbar = new FlxSprite(0, FlxG.height - 80).makeGraphic(Std.int(FlxG.width * 1.1), 100, 0xFF2d3131);
		taskbar.screenCenter(X);
		taskbar.scrollFactor.set(0, 0);
		add(taskbar);

		buildApps();

		frontBg = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		frontBg.screenCenter();
		frontBg.alpha = 0.15;
		frontBg.scrollFactor.set(0, 0);
		add(frontBg);
		FlxTween.tween(frontBg, {alpha: 0}, 1, {ease: FlxEase.quadInOut});

		grpOptions = new FlxTypedGroup<Alphabet>();
		add(grpOptions);

		for (num => option in options)
		{
			var optionText:Alphabet = new Alphabet(buttonPosX, 0, Language.getPhrase('options_$option', option), true);
			optionText.setScale(0.85);
			optionText.y = (FlxG.height / 2) + (78 * (num - (options.length / 2))) - 25;
			optionText.scrollFactor.set(0, 0);
			grpOptions.add(optionText);
		}

		selectorLeft = new Alphabet(0, 0, '>', true);
		selectorLeft.setScale(0.85);
		selectorLeft.scrollFactor.set(0, 0);
		add(selectorLeft);

		selectorRight = new Alphabet(0, 0, '<', true);
		selectorRight.setScale(0.85);
		selectorRight.scrollFactor.set(0, 0);
		add(selectorRight);

		browser = new FlxSprite(0, 0);
		browser.frames = Paths.getSparrowAtlas(imagePath + "browser");
		browser.setGraphicSize(896);
		browser.updateHitbox();
		browser.animation.addByPrefix('normal', '1', 1, true);
		browser.animation.addByPrefix('incognito', '2', 1, true);
		browser.animation.play('normal');
		browser.scrollFactor.set(0, 0);
		browser.screenCenter();
		browser.y -= 20;
		browser.visible = false;
		browserY = browser.y;
		add(browser);

		browserText = new FlxText(browser.x + 90, browser.y + 18, browser.width - 100, 'https://youtube.com', 30);
		browserText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 30, 0xFF3c4f7f, LEFT);
		browserText.scrollFactor.set(0, 0);
		browserText.visible = false;
		browserTextY = browserText.y;
		add(browserText);

		browserIcon = new FlxSprite(0, 0);
		browserIcon.frames = Paths.getSparrowAtlas(imagePath + "browserIcon");
		browserIcon.animation.addByPrefix('idle', 'idle0', 3, true);
		browserIcon.animation.addByPrefix('hover', 'mouse0', 3, false);
		browserIcon.animation.play('idle');
		browserIcon.updateHitbox();
		browserIcon.x = browser.x + browser.width - (browserIcon.width * 0.65);
		browserIcon.y = browser.y - 13;
		browserIcon.scrollFactor.set(0, 0);
		browserIcon.visible = false;
		browserIconY = browserIcon.y;
		add(browserIcon);

		overlay = new FlxSprite(0, 0).loadGraphic(Paths.image(imagePath + "overlay"));
		overlay.setGraphicSize(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.09));
		overlay.updateHitbox();
		overlay.scrollFactor.set(0, 0);
		overlay.screenCenter();
		add(overlay);

		fade = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		fade.screenCenter();
		fade.alpha = 1;
		fade.scrollFactor.set(0, 0);
		add(fade);
		FlxTween.tween(fade, {alpha: 0}, 0.6, {ease: FlxEase.quadOut});

		changeSelection();
		ClientPrefs.saveSettings();
		resetIdleTimer();

		super.create();
	}

	function buildApps():Void
	{
		var path:String = imagePath + "apps";
		var size:Int = 60;
		var gap:Float = 0;
		var yPos:Float = taskbar.y + 2;
		var appAnims:Array<String> = ["dozirc", "retro", "hivemine", "insatian", "atrocean", "izzy", "saku", "config"];

		for (i in 0...appAnims.length)
		{
			var appAnim:String = appAnims.slice(i, i + 1).shift();
			var app:FlxSprite = new FlxSprite(0, 0);
			app.frames = Paths.getSparrowAtlas(path);
			app.animation.addByPrefix('idle', appAnim + '0', 3, true);
			app.animation.addByPrefix('press', "mouse" + appAnim + '0', 3, true);
			app.animation.addByPrefix('hover', "press" + appAnim + '0', 3, true);
			app.animation.play(i == 7 ? 'hover' : 'idle');
			app.setGraphicSize(size);
			app.updateHitbox();
			app.scrollFactor.set(0, 0);
			app.x = 90 + gap + (appAnim == "config" ? 5 : 0);
			app.y = yPos;
			add(app);
			taskBarApps.push(app);
			gap += size + 20;
		}
	}

	function openBrowser(appIndex:Int):Void
	{
		if (browser == null || browserText == null) return;
		if (appIndex == 0 || appIndex == 7) return;

		browserOpenForApp = appIndex;
		browser.visible = true;
		browser.animation.play(appIndex == 6 ? 'incognito' : 'normal');
		browserIcon.visible = true;
		browserText.visible = true;
		browserText.color = appIndex == 6 ? 0xFFFFFFFF : 0xFF3c4f7f;
		FlxG.sound.play(Paths.sound('scrollMenu'));

		tweenBrowser();

		if (appIndex == 6)
			playAnimIfDifferent('anims/oops', true);
		else if (curAnim == 'anims/oops')
			playAnimIfDifferent('anims/default', true);

		browserText.text = appURLs.exists(appIndex) ? appURLs.get(appIndex) : "https://youtube.com";
		resetIdleTimer();
	}

	function closeBrowser():Void
	{
		if (browserOpenForApp == -1) return;

		var oldApp = taskBarApps.slice(browserOpenForApp, browserOpenForApp + 1).shift();
		if (oldApp != null && oldApp.animation != null)
			oldApp.animation.play(browserOpenForApp == 7 ? 'hover' : 'idle', false);

		if (browserOpenForApp == 6)
		{
			new FlxTimer().start(0.3, function(_:FlxTimer)
			{
				if (dozirc != null && curAnim == 'anims/oops' && !browser.visible)
					playAnimIfDifferent('anims/default', true);
			});
		}

		browserOpenForApp = -1;
		FlxG.sound.play(Paths.sound('cancelMenu'));
		if (browser != null)
		{
			browser.visible = false;
			browserIcon.visible = false;
			browserText.visible = false;
		}
		resetIdleTimer();
	}

	function openSelectedSubstate(label:String)
	{
		closeBrowser();
		canSleep = false;
		if (backBg != null) backBg.visible = true;
		var settingsApp = taskBarApps.slice(7, 8).shift();
		if (settingsApp != null && settingsApp.animation != null)
			settingsApp.animation.play('press', false);

		switch(label)
		{
			case 'Note Colors':
				openSubState(new options.NotesColorSubState());
			case 'Controls':
				playAnimIfDifferent('anims/controls', false);
				openSubState(new options.ControlsSubState());
			case 'Graphics':
				playAnimIfDifferent('anims/cpu', false);
curAnim = 'anims/sleeping';
dozirc.anim.play('anims/sleeping', true);
}
else
{
curAnim = 'anims/sleepy';
dozirc.anim.play('anims/sleepy', true);
idleTimer.start(3, function(_:FlxTimer) { dozircSleep(); });
}
}				openSubState(new options.GraphicsSettingsSubState());
			case 'Visuals':
				playAnimIfDifferent('anims/glow', false);
				openSubState(new options.VisualsSettingsSubState());
			case 'Gameplay':
				playAnimIfDifferent('anims/online', false);
				openSubState(new options.GameplaySettingsSubState());
			case 'Adjust Delay and Combo':
				playAnimIfDifferent('anims/confused', false);
				MusicBeatState.switchState(new options.NoteOffsetState());
			case 'Language':
				openSubState(new options.LanguageSubState());
		}
	}

	override function closeSubState()
	{
		super.closeSubState();
		ClientPrefs.saveSettings();
		canSleep = true;
		if (backBg != null) backBg.visible = false;
		var settingsApp = taskBarApps.slice(7, 8).shift();
		if (settingsApp != null && settingsApp.animation != null)
			settingsApp.animation.play('hover', false);
		updateDozircForOption(options.slice(curSelected, curSelected + 1).shift());
		resetIdleTimer();
		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end
	}

	function exitOptionsMenu():Void
	{
		if (isShuttingDown) return;
		isShuttingDown = true;
		canSleep = false;
		closeBrowser();
		playAnimIfDifferent('anims/signAlone', true);
		if (signText != null)
		{
			signText.visible = true;
			signText.text = "BYE";
		}
		FlxG.sound.play(Paths.sound('cancelMenu'));
		if (FlxG.sound.music != null && !onPlayState)
			FlxG.sound.music.fadeOut(0.8);

		FlxTween.tween(fade, {alpha: 1}, 0.25, {
			startDelay: 0.55,
			ease: FlxEase.quadInOut,
			onComplete: function(_:FlxTween)
			{
				cancelTweens();
				if (onPlayState)
				{
					StageData.loadDirectory(PlayState.SONG);
					LoadingState.loadAndSwitchState(new PlayState());
					if (FlxG.sound.music != null) FlxG.sound.music.volume = 0;
				}
				else
				{
					MusicBeatState.switchState(new MainMenuState());
				}
			}
		});
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (isShuttingDown || subState != null) return;

		if (controls.UI_UP_P)
			changeSelection(-1);
		if (controls.UI_DOWN_P)
			changeSelection(1);

		var backPressed:Bool = controls.BACK;
		#if android
		if (FlxG.android.justReleased.BACK)
			backPressed = true;
		#end

		if (backPressed)
		{
			if (browserOpenForApp != -1)
				closeBrowser();
			else
				exitOptionsMenu();
			return;
		}
		else if (controls.ACCEPT)
		{
			openSelectedSubstate(options.slice(curSelected, curSelected + 1).shift());
			return;
		}

		#if mobile
		for (touch in FlxG.touches.justStarted())
		{
			resetIdleTimer();
			if (browser != null && browser.visible && browserIcon != null && touch.overlaps(browserIcon))
			{
				closeBrowser();
				return;
			}

			for (i in 0...taskBarApps.length)
			{
				var app = taskBarApps.slice(i, i + 1).shift();
				if (app != null && touch.overlaps(app))
				{
					if (i == 0)
					{
						app.animation.play('press', false);
						app.color = 0xFF266ca2;
						exitOptionsMenu();
					}
					else if (browserOpenForApp == i)
					{
						closeBrowser();
					}
					else
					{
						closeBrowser();
						app.animation.play('press', false);
						openBrowser(i);
					}
					return;
				}
			}

			if (browser == null || !browser.visible)
			{
				for (num in 0...grpOptions.members.length)
				{
					var item = grpOptions.members.slice(num, num + 1).shift();
					if (item != null && touch.overlaps(item))
					{
						if (curSelected != num)
						{
							curSelected = num;
							changeSelection();
						}
						else
						{
							openSelectedSubstate(options.slice(curSelected, curSelected + 1).shift());
						}
						return;
					}
				}
			}
		}
		#else
		if (FlxG.mouse.justPressed)
		{
			resetIdleTimer();
			if (browser != null && browser.visible && browserIcon != null && FlxG.mouse.overlaps(browserIcon))
			{
				closeBrowser();
				return;
			}

			for (i in 0...taskBarApps.length)
			{
				var app = taskBarApps.slice(i, i + 1).shift();
				if (app != null && FlxG.mouse.overlaps(app))
				{
					if (i == 0)
					{
						app.animation.play('press', false);
						app.color = 0xFF266ca2;
						exitOptionsMenu();
					}
					else if (browserOpenForApp == i)
					{
						closeBrowser();
					}
					else
					{
						closeBrowser();
						app.animation.play('press', false);
						openBrowser(i);
					}
					return;
				}
			}

			if (browser == null || !browser.visible)
			{
				for (num in 0...grpOptions.members.length)
				{
					var item = grpOptions.members.slice(num, num + 1).shift();
					if (item != null && FlxG.mouse.overlaps(item))
					{
						if (curSelected != num)
						{
							curSelected = num;
							changeSelection();
						}
						else
						{
							openSelectedSubstate(options.slice(curSelected, curSelected + 1).shift());
						}
						return;
					}
				}
			}
		}
		#end
	}

	function updateDozircForOption(label:String):Void
	{
		if (label == null) return;
		switch (label.toUpperCase())
		{
			case 'CONTROLS':
				playAnimIfDifferent('anims/controls', true);
			case 'ADJUST DELAY AND COMBO':
				playAnimIfDifferent('anims/confused', true);
			case 'GRAPHICS':
				playAnimIfDifferent('anims/cpu', true);
			case 'VISUALS':
				playAnimIfDifferent('anims/glow', true);
			case 'GAMEPLAY':
				playAnimIfDifferent('anims/online', true);
			default:
				playAnimIfDifferent('anims/default', true);
		}
	}

	function changeSelection(change:Int = 0)
	{
		curSelected = FlxMath.wrap(curSelected + change, 0, options.length - 1);

		for (num in 0...grpOptions.members.length)
		{
			var item = grpOptions.members.slice(num, num + 1).shift();
			if (item != null)
			{
				item.targetY = num - curSelected;
				item.alpha = 0.6;
				if (item.targetY == 0)
				{
					item.alpha = 1;
					selectorLeft.x = item.x - 50;
					selectorLeft.y = item.y;
					selectorRight.x = item.x + item.width + 15;
					selectorRight.y = item.y;
				}
			}
		}
		FlxG.sound.play(Paths.sound('scrollMenu'));
		updateDozircForOption(options.slice(curSelected, curSelected + 1).shift());
	}

	function playAnimIfDifferent(animName:String, doesTextChangeBop:Bool = true):Void
	{
		if (dozirc == null || signText == null) return;

		if (animName != curAnim || signText.text != curText)
		{
			resetIdleTimer();
			dozirc.x = dozircX;
			if (signText != null) signText.visible = false;
			if (doesTextChangeBop) tweenDozirc();
			curAnim = animName;
			curText = signText.text;
			dozirc.anim.play(animName, true);

			var defaultOffsetX:Float = 83;
			switch (animName)
			{
				case 'anims/pause': dozirc.x = dozircX + defaultOffsetX + 9;
				case 'anims/cpu': dozirc.x = dozircX + defaultOffsetX + 50;
				case 'anims/gpu': dozirc.x = dozircX + defaultOffsetX + 74;
				case 'anims/glow': dozirc.x = dozircX + defaultOffsetX + 207;
			}
		}
	}

	function tweenDozirc():Void
	{
		if (dozirc == null) return;
		cancelTweens();
		dozirc.y = dozircY;
		signText.y = signTextY;

		dozircTweens.push(FlxTween.tween(dozirc, {y: dozircY + 10}, 0.05, {
			ease: FlxEase.quartOut,
			onComplete: function(_:FlxTween)
			{
				dozircTweens.push(FlxTween.tween(dozirc, {y: dozircY}, 0.05, {ease: FlxEase.quadOut}));
			}
		}));
		dozircTweens.push(FlxTween.tween(signText, {y: signTextY + 10}, 0.05, {
			ease: FlxEase.quartOut,
			onComplete: function(_:FlxTween)
			{
				dozircTweens.push(FlxTween.tween(signText, {y: signTextY}, 0.05, {ease: FlxEase.quadOut}));
			}
		}));
	}

	function tweenBrowser():Void
	{
		if (browser == null) return;
		cancelTweens();
		browser.y = browserY - 3;

		var targets:Array<FlxSprite> = [browser, browserIcon, browserText];
		var baseYs:Array<Float> = [browserY, browserIconY, browserTextY];
		for (idx in 0...targets.length)
		{
			var obj = targets.slice(idx, idx + 1).shift();
			var origY = baseYs.slice(idx, idx + 1).shift();
			browserTweens.push(FlxTween.tween(obj, {y: origY + 3}, 0.03, {
				ease: FlxEase.quartOut,
				onComplete: function(_:FlxTween)
				{
					browserTweens.push(FlxTween.tween(obj, {y: origY}, 0.03, {ease: FlxEase.quadOut}));
				}
			}));
		}
	}

	function cancelTweens():Void
	{
		for (t in dozircTweens) if (t != null) t.cancel();
		dozircTweens = new Array<FlxTween>();
		for (t in browserTweens) if (t != null) t.cancel();
		browserTweens = new Array<FlxTween>();
	}

	function resetIdleTimer():Void
	{
		if (idleTimer == null) return;
		idleTimer.cancel();
		if (curAnim == 'anims/sleepy' || curAnim == 'anims/sleeping')
		{
			curAnim = 'anims/default';
			if (dozirc != null) dozirc.anim.play('anims/default', true);
		}
		idleTimer.start(5, function(_:FlxTimer) { dozircSleep(); });
	}

	function dozircSleep():Void
	{
		if (curAnim != 'anims/default' || !canSleep || browserOpenForApp == 6 || subState != null)
		{
			resetIdleTimer();
			return;
		}
		if (dozirc != null)
		{
			if (curAnim == 'anims/sleepy')
			{
				curAnim = 'anims/sleeping';
				dozirc.anim.play('anims/sleeping', true);
			}
			else
			{
				curAnim = 'anims/sleepy';
				dozirc.anim.play('anims/sleepy', true);
				idleTimer.start(3, function(_:FlxTimer) { dozircSleep(); });
			}
		}
		
}
override function destroy()
{
cancelTweens();
if (idleTimer != null) idleTimer.cancel();
ClientPrefs.loadPrefs();
super.destroy();
}
}