
module ShouldFail where

import Prelude

import Data.Kind (Type)

type family C a :: Type

data family D a :: Type
-- must fail: lhs contains a type family application
data instance D [C _a] = DC

type family E a :: Type
-- must fail: lhs contains a type family application
type instance E [C _a] = Int
