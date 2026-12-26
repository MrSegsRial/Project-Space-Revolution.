require("prototypes.industry")
require("prototypes.weapons")
data:extend({
  {type="custom-input",name="sr-open-panel",key_sequence="CONTROL + O",action="lua"}
})
data:extend{{type="custom-input",name="sr-inspect-cannon",key_sequence="",linked_game_control="open-gui",action="lua"}}
