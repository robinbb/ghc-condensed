-- !!! illegal to export a module we haven't imported.
module ShouldFail ( module List ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
