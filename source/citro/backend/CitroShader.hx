package citro.backend;

#if haxe3ds

/**
 * PICA200 shader wrapper. The 3DS GPU cannot compile GLSL at runtime.
 * Compile your shaders offline with picasso (.pica -> .shbin), put the
 * .shbin in romfs, then: var s = new CitroShader(Paths.shader("myEffect"));
 * s.bind(); ... draw ... s.unbind();
 *
 * The file buffer is kept alive for the shader's lifetime because
 * shaderProgramSetVsh stores pointers into the parsed DVLE.
 */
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
			if (R_FAILED(shaderProgramSetVsh(&this->program, &this->dvlb->DVLE[0]))) {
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

	/** vec4 uniform (use x for a plain float). */
	public function setFloat(name:String, x:Float, y:Float = 0, z:Float = 0, w:Float = 0):Void
	{
		if (!isLoaded()) return;
		untyped __cpp__('
			s8 reg = shaderProgramGetUniformRegister(&this->program, {0}.c_str());
			if (reg >= 0) C3D_FVUnifSet(GPU_VERTEX_SHADER, reg, {1}, {2}, {3}, {4});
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
			if (this->loaded) { shaderProgramFree(&this->program); this->loaded = false; }
			if (this->fileBuf) { free(this->fileBuf); this->fileBuf = NULL; }
			this->dvlb = NULL;
		');
	}
}
#end