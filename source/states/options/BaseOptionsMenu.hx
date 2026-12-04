package states.options;

import citro.CitroG;
import citro.state.CitroSubState;
import citro.object.CitroText;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.ClientPrefs;
import data.backend.Paths;

@:headerInclude("3ds.h")
class BaseOptionsMenu extends CitroSubState
{
	public var category:String;
	public var title:String;

	var rows:Array<Dynamic> = [];
	var labels:Array<CitroText> = [];
	var selected:Int = 0;
	var heading:CitroText;
	var help:CitroText;

	public function new(category:String)
	{
		this.category = category;
		if (title == null) title = "Options";
		super(0xB2002EC5);
		buildRows();
	}

	public function buildRows():Void {}

	public function addBool(label:String, field:String, description:String):Void
		rows.push({label: label, field: field, description: description, kind: "bool"});

	public function addInt(label:String, field:String, description:String, min:Int, max:Int, step:Int):Void
		rows.push({label: label, field: field, description: description, kind: "int", min: min, max: max, step: step});

	public function addFloat(label:String, field:String, description:String, min:Float, max:Float, step:Float):Void
		rows.push({label: label, field: field, description: description, kind: "float", min: min, max: max, step: step});

	public function addString(label:String, field:String, description:String, values:Array<String>):Void
		rows.push({label: label, field: field, description: description, kind: "string", values: values});

	public function addDynamic(label:String, field:String, description:String, ?value:Dynamic, ?min:Float, ?max:Float, ?step:Float):Void
	{
		var choices:Array<Dynamic> = Std.isOfType(value, Array) ? cast value : null;
		rows.push({
			label: label, field: field, description: description, kind: "dynamic",
			values: choices, mode: choices != null ? "change" : "action",
			min: min == null ? 0 : min, max: max == null ? 1 : max, step: step == null ? 0.1 : step
		});
	}

	override public function create():Void
	{
		super.create();

		var fontPath = "romfs:/assets/fonts/alafandy.bcfnt";

		heading = new CitroText(0, 8, title);
		heading.alignment = Align.CENTER;
		heading.scale.set(0.5, 0.5);
		heading.color = 0xFFFFFFFF;
		heading.bottom = true;
		heading.loadFont(fontPath);
		add(heading);

		for (i in 0...rows.length)
		{
			var label = new CitroText(0, 48 + i * 20, "");
			label.alignment = Align.CENTER;
			label.scale.set(0.42, 0.42);
			label.color = 0xFFFFFFFF;
			label.bottom = true;
			label.loadFont(fontPath);
			labels.push(label);
			add(label);
		}

		help = new CitroText(0, 208, "");
		help.alignment = Align.CENTER;
		help.scale.set(0.32, 0.32);
		help.color = 0xFFAAAAAA;
		help.bottom = true;
		help.loadFont(fontPath);
		add(help);
		refresh();
	}

	function readValue(row:Dynamic):Dynamic
	{
		if (row.kind == "volume") return CitroG.sound.volume;
		if (category == "GameplaySettings" && row.field != null)
			return ClientPrefs.data.gameplaySettings.get(row.field);
		return Reflect.field(ClientPrefs.data, row.field);
	}

	function writeValue(row:Dynamic, value:Dynamic):Void
	{
		if (row.kind == "volume")
		{
			CitroG.sound.setMusicVolume(value);
			CitroG.sound.setSoundVolume(value);
			return;
		}
		if (category == "GameplaySettings" && row.field != null)
		{
			ClientPrefs.data.gameplaySettings.set(row.field, value);
			return;
		}
		Reflect.setField(ClientPrefs.data, row.field, value);
		if (row.field == "framerate") CitroG.targetFps = Std.int(value);
		if (row.field == "showFPS" && Main.fpsVar != null) Main.fpsVar.visible = value == true;
	}

	function changeValue(row:Dynamic, direction:Int):Void
	{
		var value:Dynamic = readValue(row);
		var kind:String = row.kind;
		if (kind == "dynamic")
		{
			if (row.values != null && row.values.length > 0) kind = "string";
			else if (Std.isOfType(value, Bool)) kind = "bool";
			else if (Std.isOfType(value, Int)) kind = "int";
			else if (Std.isOfType(value, Float)) kind = "float";
			else return;
		}

		switch (kind)
		{
			case "bool":
				writeValue(row, value != true);
			case "int", "float", "volume":
				var minimum:Float = row.min == null ? 0 : row.min;
				var maximum:Float = row.max == null ? 1 : row.max;
				var increment:Float = row.step == null ? 0.1 : row.step;
				var numeric:Float = value == null ? minimum : Std.parseFloat(Std.string(value));
				if (Math.isNaN(numeric)) numeric = minimum;
				numeric += increment * direction;
				numeric = Math.max(minimum, Math.min(maximum, numeric));
				writeValue(row, kind == "int" ? Std.int(numeric) : numeric);
			case "string":
				if (row.values == null || row.values.length == 0) return;
				var idx:Int = -1;
				for (i in 0...row.values.length)
					if (Std.string(row.values[i]) == Std.string(value)) { idx = i; break; }
				if (idx < 0) idx = 0;
				idx = Std.int((idx + direction + row.values.length) % row.values.length);
				writeValue(row, row.values[idx]);
		}
		ClientPrefs.saveSettings();
		refresh();
	}

	function refresh():Void
	{
		for (i in 0...rows.length)
		{
			var row = rows[i];
			var value:Dynamic = readValue(row);
			var shown:String = Std.string(value);

			var kind:String = row.kind;
			if (kind == "dynamic")
			{
				if (row.values != null && row.values.length > 0) kind = "string";
				else if (Std.isOfType(value, Bool)) kind = "bool";
			}

			switch (kind)
			{
				case "bool": shown = (value == true) ? "ON" : "OFF";
				case "volume": shown = Std.int(Std.parseFloat(Std.string(value)) * 100) + "%";
				case "float": shown = Std.string(Math.round(Std.parseFloat(Std.string(value)) * 100) / 100);
				case "int": shown = Std.string(Std.int(Std.parseFloat(Std.string(value))));
				case "string": shown = value == null ? "" : Std.string(value);
			}

			if (row.kind == "dynamic" && row.mode == "action")
				labels[i].text = (i == selected ? "> " : "  ") + row.label;
			else
				labels[i].text = (i == selected ? "> " : "  ") + row.label + ": " + shown;
			labels[i].color = i == selected ? 0xFFFFFF00 : 0xFFFFFFFF;
		}
		if (rows.length > 0) help.text = rows[selected].description;
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);
		if (rows.length == 0)
		{
			if (HID.keyPressed(HIDKey.B)) close();
			return;
		}

		if (HID.keyPressed(HIDKey.UP))
		{
			selected = (selected - 1 + rows.length) % rows.length;
			CitroG.sound.play(Paths.sound('scroll_sound')); refresh();
		}
		if (HID.keyPressed(HIDKey.DOWN))
		{
			selected = (selected + 1) % rows.length;
			CitroG.sound.play(Paths.sound('scroll_sound')); refresh();
		}

		var row = rows[selected];
		if (HID.keyPressed(HIDKey.LEFT) || HID.keyPressed(HIDKey.RIGHT))
		{
			if (row.kind != "bool" && row.mode != "action")
			{
				changeValue(row, HID.keyPressed(HIDKey.LEFT) ? -1 : 1);
				CitroG.sound.play(Paths.sound('scroll_sound'));
			}
		}
		if (HID.keyPressed(HIDKey.A))
		{
			if (row.kind == "bool")
			{
				changeValue(row, 1);
				CitroG.sound.play(Paths.sound('confirm_sound'));
			}
			else if (row.kind == "dynamic" && row.mode == "action" && row.field == "signInAction")
			{
				ClientPrefs.saveSettings();
				close();
				GameState.switchState(new states.online.AccountState());
			}
		}
		if (HID.keyPressed(HIDKey.B))
		{
			ClientPrefs.saveSettings();
			CitroG.sound.play(Paths.sound('cancel_sound'));
			close();
		}
	}
}