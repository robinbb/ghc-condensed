
-- #2572

module Foo where

import Data.Int (Int)
import Prelude (undefined)

type GTypeFun = forall a . a -> ()

gmapType :: Int -> GTypeFun
gmapType _ (_ :: a) = undefined
