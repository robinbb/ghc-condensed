module ShouldFail where
-- !!! Testing bogus (or existential) type variables
import Prelude

data T a = K a b
