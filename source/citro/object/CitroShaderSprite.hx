package citro.object;

import citro.backend.CitroShader;

class CitroShaderSprite extends CitroSprite
{
    public var shader:CitroShader = null;
    public var shaderParams:Map<String, Float> = new Map();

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

    override function update():Bool {
        if (shader != null && shader.isLoaded()) {
            shader.bind();
            for (name in shaderParams.keys()) {
                shader.setFloat(name, shaderParams.get(name));
            }
        }

        var result = super.update();
        
        if (shader != null && shader.isLoaded()) {
            shader.unbind();
        }

        return result;
    }

    override function destroy() {
        if (shader != null) {
            shader.destroy();
            shader = null;
        }
        shaderParams = null;
        super.destroy();
    }
}