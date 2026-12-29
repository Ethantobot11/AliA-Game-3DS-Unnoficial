package citro.state;

import citro.state.CitroState;
import citro.state.CitroSubState;
import citro.backend.CitroColor;
import citro.object.CitroObject;
import citro.object.CitroSprite;
import citro.CitroG;

class CitroSubState extends CitroState {
    public function new(color:CitroColor = 0x0) {
        super();

        final y:Int = 2;
        for (i in 0...y) {
            var col:CitroSprite = new CitroSprite();
            var w:Int = (i == 0) ? CitroG.WIDTH : CitroG.BOTTOM_WIDTH;
            
            col.makeGraphic(w, 240, color);
            col.bottom = (i == 1);
            add(col);
        }
    }

    override function destroy() {
        super.destroy();
    }

    public function close() {
        destroy();
        CitroG.substate = null;
    }

    override function openSubstate(substate:CitroSubState) {
        return;
        super.openSubstate(substate);
    }

    override function add(member:CitroObject) {
        super.add(member);
    }

    override function create() {
        super.create();
    }

    override function insert(index:Int, member:CitroObject) {
        super.insert(index, member);
    }

    override function update(delta:Int) {
        super.update(delta);
    }
}























