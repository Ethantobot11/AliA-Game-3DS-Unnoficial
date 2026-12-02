package citro.backend;

#if haxe3ds

/**
 * PICA200 shader wrapper with proper Citro2D attribute compatibility.
 * 
 * Citro2D vertex format:
 *   - Attribute 0: position (vec3)
 *   - Attribute 1: texcoord0 (vec2)
 *   - Attribute 2: color (vec4)
 */
@:headerCode('
#include <3ds.h>
#include <citro3d.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
')
@:headerClassCode('
    shaderProgram_s program;
    DVLB_s* dvlb;
    void* fileBuf;
    bool loaded;
    int vshUniformReg;
    int gshUniformReg;
')
class CitroShader
{
    public var path(default, null):String;
    public var isVertexShader(default, null):Bool = true;

    public function new(?path:String)
    {
        untyped __cpp__('
            this->dvlb = NULL;
            this->fileBuf = NULL;
            this->loaded = false;
            this->vshUniformReg = -1;
            this->gshUniformReg = -1;
        ');
        if (path != null) load(path);
    }

    public function load(path:String):Bool
    {
        if (isLoaded()) destroy();
        this.path = path;

        untyped __cpp__('
            FILE* f = fopen({0}.c_str(), "rb");
            if (!f) {
                printf("[CitroShader] Failed to open: %s\\n", {0}.c_str());
                return false;
            }
            
            fseek(f, 0, SEEK_END);
            long sz = ftell(f);
            fseek(f, 0, SEEK_SET);
            
            if (sz <= 0) {
                printf("[CitroShader] Invalid file size: %ld\\n", sz);
                fclose(f);
                return false;
            }
            
            void* buf = malloc(sz);
            if (!buf) {
                printf("[CitroShader] Failed to allocate %ld bytes\\n", sz);
                fclose(f);
                return false;
            }
            
            size_t read = fread(buf, 1, sz, f);
            fclose(f);
            
            if (read != (size_t)sz) {
                printf("[CitroShader] Read mismatch: %zu vs %ld\\n", read, sz);
                free(buf);
                return false;
            }

            this->dvlb = DVLB_ParseFile((u32*)buf, (u32)sz);
            if (!this->dvlb) {
                printf("[CitroShader] DVLB_ParseFile failed\\n");
                free(buf);
                return false;
            }

            printf("[CitroShader] Loaded DVLE count: %d\\n", this->dvlb->numDVLE);

            shaderProgramInit(&this->program);
            Result res = shaderProgramSetVsh(&this->program, &this->dvlb->DVLE[0]);
            if (R_FAILED(res)) {
                printf("[CitroShader] Failed to set vertex shader: 0x%08X\\n", res);
                shaderProgramFree(&this->program);
                free(buf);
                this->dvlb = NULL;
                return false;
            }
            
            if (this->dvlb->numDVLE > 1) {
                shaderProgramSetGsh(&this->program, &this->dvlb->DVLE[1], 0);
            }

            this->vshUniformReg = shaderProgramGetUniformRegister(&this->program, "binaryIntensity");
            this->gshUniformReg = shaderProgramGetUniformRegister(&this->program, "negativity");
            
            printf("[CitroShader] Uniform regs - binaryIntensity: %d, negativity: %d\\n", 
                   this->vshUniformReg, this->gshUniformReg);

            this->fileBuf = buf;
            this->loaded = true;
            
            printf("[CitroShader] Successfully loaded: %s\\n", {0}.c_str());
        ', path);

        return isLoaded();
    }

    public inline function isLoaded():Bool return untyped __cpp__('this->loaded');

    public function bind():Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            C3D_BindProgram(&this->program);
            C3D_AttrInfo* attrInfo = C3D_GetAttrInfo();
            AttrInfo_Init(attrInfo);
            AttrInfo_AddLoader(attrInfo, 0, GPU_FLOAT, 3);
            AttrInfo_AddLoader(attrInfo, 1, GPU_FLOAT, 2);
            AttrInfo_AddLoader(attrInfo, 2, GPU_FLOAT, 4);
        ');
    }

    public function unbind():Void
    {
        untyped __cpp__('C3D_BindProgram(NULL);');
    }

    public function setFloat(name:String, x:Float, y:Float = 0, z:Float = 0, w:Float = 0):Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            s8 reg = shaderProgramGetUniformRegister(&this->program, {0}.c_str());
            if (reg >= 0) {
                C3D_FVUnifSet(GPU_VERTEX_SHADER, reg, {1}, {2}, {3}, {4});
            } else {
                printf("[CitroShader] Uniform \'%s\' not found\\n", {0}.c_str());
            }
        ', name, x, y, z, w);
    }

    public function setFloatFragment(name:String, x:Float, y:Float = 0, z:Float = 0, w:Float = 0):Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            s8 reg = shaderProgramGetUniformRegister(&this->program, {0}.c_str());
            if (reg >= 0) {
                C3D_FVUnifSet(GPU_FRAGMENT_SHADER, reg, {1}, {2}, {3}, {4});
            }
        ', name, x, y, z, w);
    }

    public function setBool(name:String, value:Bool):Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            s8 reg = shaderProgramGetUniformRegister(&this->program, {0}.c_str());
            if (reg >= 0) C3D_BVUnifSet(GPU_VERTEX_SHADER, reg, {1});
        ', name, value);
    }

    public function setInt(name:String, x:Int, y:Int = 0, z:Int = 0, w:Int = 0):Void
    {
        if (!isLoaded()) return;
        untyped __cpp__('
            s8 reg = shaderProgramGetUniformRegister(&this->program, {0}.c_str());
            if (reg >= 0) C3D_IVUnifSet(GPU_VERTEX_SHADER, reg, {1}, {2}, {3}, {4});
        ', name, x, y, z, w);
    }

    public function destroy():Void
    {
        untyped __cpp__('
            if (this->loaded) {
                shaderProgramFree(&this->program);
                this->loaded = false;
            }
            if (this->fileBuf) {
                free(this->fileBuf);
                this->fileBuf = NULL;
            }
            if (this->dvlb) {
                this->dvlb = NULL;
            }
        ');
    }
}
#end