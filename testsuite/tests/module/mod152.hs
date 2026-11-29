-- !!! ambiguous re-exportation.
module M (module Prelude,id) where
import Prelude
id x = x;
