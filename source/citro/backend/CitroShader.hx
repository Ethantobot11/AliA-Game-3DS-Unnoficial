package citro.backend;

#if haxe3ds

@:headerCode('
#include <3ds.h>
#include <citro3d.h>
#include <stdio.h>
#include <stdlib.h>
')
@:headerClassCode('
    shaderProgram_s program;
    DVLB_s* dvlb;
    void* fileBuf;
    bool loaded;
')
class CitroShader
{
    public var path(default, null):String;

    public function new(?path:String)
    {
        untyped __cpp__('this->dvlb = NULL; this->fileBuf = NULL; this->loaded = false;');
        if (path != null) load(path);
    }

    public function load(path:String):Bool
    {
        if (isLoaded()) destroy();
        this.path = path;

        untyped __cpp__('
            FILE* f = fopen({0}.c_str(), "rb");
            if (!f) return false;
            fseek(f, 0, SEEK_END); long sz = ftell(f); fseek(f, 0, SEEK_SET);
            if (sz <= 0) { fclose(f); return false; }
            void* buf = malloc(sz);
            if (!buf) { fclose(f); return false; }
            fread(buf, 1, sz, f); fclose(f);

            this->dvlb = DVLB_ParseFile((u32*)buf, (u32)sz);
            if (!this->dvlb) { free(buf); return false; }

            shaderProgramInit(&this->program);
            Result res = shaderProgramSetVsh(&this->program, &this->dvlb->DVLE[0]);
            if (R_FAILED(res)) {
                shaderProgramFree(&this->program); free(buf); this->dvlb = NULL; return false;
            }
            if (this->dvlb->numDVLE > 1) shaderProgramSetGsh(&this->program, &this->dvlb->DVLE[1], 0);

            this->fileBuf = buf;
            this->loaded = true;
        ', path);

        return isLoaded();
    }

    public inline function isLoaded():Bool return untyped __cpp__('this->loaded');

    public function bind():Void
    {
        if (isLoaded()) untyped __cpp__('C3D_BindProgram(&this->program);');
    }

    public function unbind():Void
    {
        untyped __cpp__('C3D_BindProgram(NULL);');
    }

    public function setFloat(name:String, x:Float):Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            s8 reg = shaderInstanceGetUniformLocation(this->program.vertexShader, {0}.c_str());
            if (reg >= 0) C3D_FVUnifSet(GPU_VERTEX_SHADER, reg, {1}, 0.0, 0.0, 0.0);
        ', name, x);
    }

    public function setVec2(name:String, x:Float, y:Float):Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            s8 reg = shaderInstanceGetUniformLocation(this->program.vertexShader, {0}.c_str());
            if (reg >= 0) C3D_FVUnifSet(GPU_VERTEX_SHADER, reg, {1}, {2}, 0.0, 0.0);
        ', name, x, y);
    }

    public function destroy():Void
    {
        untyped __cpp__('
            if (this->loaded) { shaderProgramFree(&this->program); this->loaded = false; }
            if (this->fileBuf) { free(this->fileBuf); this->fileBuf = NULL; }
            this->dvlb = NULL;
        ');
    }
}
#end