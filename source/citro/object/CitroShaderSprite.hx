package citro.object;

import citro.object.CitroSprite;
import citro.backend.CitroShader;

class CitroShaderSprite extends CitroSprite
{
    public var shader:CitroShader = null;
    public var shaderParams:Map<String, Dynamic> = new Map();

    public function new(x:Float = 0, y:Float = 0, ?shaderPath:String) {
        super(x, y);
        if (shaderPath != null) {
            shader = new CitroShader();
            if (!shader.load(shaderPath)) {
                trace('[CitroShaderSprite] Failed to load shader: $shaderPath');
                shader = null;
            }
        }
    }

    public function setShaderParam(name:String, value:Float):Void {
        shaderParams.set(name, value);
    }

    public function setShaderVec2(name:String, x:Float, y:Float):Void {
        shaderParams.set(name, [x, y]);
    }

    override function update():Bool {
        if (shader != null && shader.isLoaded()) {
            shader.bind();
            for (name in shaderParams.keys()) {
                var val = shaderParams.get(name);
                if (Std.isOfType(val, Float) || Std.isOfType(val, Int)) {
                    shader.setFloat(name, Std.parseFloat(Std.string(val)));
                } else if (Std.isOfType(val, Array)) {
                    var arr:Array<Float> = cast val;
                    shader.setVec2(name, arr[0], arr[1]);
                }
            }
        }

        var result = super.update();
        
        if (shader != null && shader.isLoaded()) {
            shader.unbind();
        }

        return result;
    }

    override function destroy() {
        if (shader != null) { shader.destroy(); shader = null; }
        shaderParams = null;
        super.destroy();
    }
}























