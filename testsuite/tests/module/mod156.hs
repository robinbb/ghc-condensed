-- !!! non-ambiguous re-exportation.
module M (module Prelude) where
import Prelude
id x = x;
