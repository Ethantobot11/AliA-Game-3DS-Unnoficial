package citro.object;

import citro.backend.CitroShader;

class CitroShaderSprite extends CitroSprite
{
    public var shader:CitroShader = null;

    public function new(x:Float = 0, y:Float = 0, ?shaderPath:String) {
        super(x, y);
        if (shaderPath != null) {
            shader = new CitroShader(shaderPath);
            shader.load(shaderPath);
        }
    }

    override function update():Bool {
        if (shader != null && shader.isLoaded()) {
            shader.bind();
            shader.setFloat("binaryIntensity", 1.0);
            shader.setFloat("negativity", 0.5);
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
        super.destroy();
    }
}