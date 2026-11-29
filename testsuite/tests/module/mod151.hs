-- !!! ambiguous re-exportation.
module M (module M,id) where
import Prelude
id x = x;
