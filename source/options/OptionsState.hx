	function openBrowser(appIndex:Int):Void
	{
		if (browser == null || browserText == null || browser.frames == null) return;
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

		if (browserOpenForApp < taskBarApps.length && taskBarApps[browserOpenForApp] != null)
			taskBarApps[browserOpenForApp].animation.play(browserOpenForApp == 7 ? 'hover' : 'idle', false);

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
		if (taskBarApps.length > 7 && taskBarApps[7] != null)
			taskBarApps[7].animation.play('press', false);

		switch(label)
		{
			case 'Note Colors':
				openSubState(new options.NotesColorSubState());
			case 'Controls':
				playAnimIfDifferent('anims/controls', false);
				openSubState(new options.ControlsSubState());
			case 'Graphics':
				playAnimIfDifferent('anims/cpu', false);
				openSubState(new options.GraphicsSettingsSubState());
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
		if (taskBarApps.length > 7 && taskBarApps[7] != null)
			taskBarApps[7].animation.play('hover', false);
		updateDozircForOption(options[curSelected]);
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
			openSelectedSubstate(options[curSelected]);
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
				var app = taskBarApps[i];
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
					var item = grpOptions.members[num];
					if (item != null && touch.overlaps(item))
					{
						if (curSelected != num)
						{
							curSelected = num;
							changeSelection();
						}
						else
						{
							openSelectedSubstate(options[curSelected]);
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
				var app = taskBarApps[i];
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
					var item = grpOptions.members[num];
					if (item != null && FlxG.mouse.overlaps(item))
					{
						if (curSelected != num)
						{
							curSelected = num;
							changeSelection();
						}
						else
						{
							openSelectedSubstate(options[curSelected]);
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
			var item = grpOptions.members[num];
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
		updateDozircForOption(options[curSelected]);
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
			var obj = targets[idx];
			var origY = baseYs[idx];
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