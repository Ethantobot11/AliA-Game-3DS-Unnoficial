package flixel.system;

/**
 * Citro 3DS Compatible Shader Wrapper.
 * 
 * NOTE: The 3DS PICA200 GPU does NOT support runtime GLSL compilation.
 * Shaders must be pre-compiled into `.shbin` files. This class loads 
 * pre-compiled binaries instead of raw GLSL strings.
 */
class FlxShader
{
    public var custom:Bool = false;
    public var save:Bool = true;
    
    @:noCompletion
    private var _shbinPath:String;
    
    @:noCompletion
    @:headerClassCode("shaderProgram_s _program;")
    private var _program:Dynamic; 

    public function new(?shbinPath:String, ?save:Bool)
    {
        if (save != null) this.save = save;
        _shbinPath = shbinPath;
    }

    /**
     * Initializes the shader by loading the pre-compiled .shbin file.
     * Call this after Citro3D (C3D_Init) has been initialized.
     */
    public function init():Bool
    {
        if (_shbinPath == null) return false;

        #if (cpp && !wiiu && !cafe)
        return untyped __cpp__('
            DVLB_s* dvlb = DVLB_ParseFile((u32*){0}.c_str(), 0);
            if (dvlb != nullptr) {
                shaderProgramInit(&this->_program);
                shaderProgramSetVsh(&this->_program, &dvlb->DVLE[0]);
                return true;
            }
            return false;
        ', _shbinPath);
        #else
        return false;
        #end
    }

    /** Binds the shader program for rendering. */
    public function bind():Void
    {
        #if (cpp && !wiiu && !cafe)
        untyped __cpp__('C3D_BindProgram(&this->_program);');
        #end
    }

    /** Unbinds the shader program. */
    public function unbind():Void
    {
        #if (cpp && !wiiu && !cafe)
        untyped __cpp__('C3D_BindProgram(NULL);');
        #end
    }

    public function destroy():Void
    {
        #if (cpp && !wiiu && !cafe)
        untyped __cpp__('shaderProgramFree(&this->_program);');
        #end
        _program = null;
    }
}