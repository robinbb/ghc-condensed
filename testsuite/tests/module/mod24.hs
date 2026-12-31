module ShouldFail where
-- !!! Testing duplicate type variables
import Prelude

data T a a = K a a
