
module T700 where

import Data.Maybe (Maybe(Just))
import Prelude (error)

-- These two should behave the same way

f,g :: (forall a. Maybe a) -> (forall a. a)

f x = case x of Just y -> y
                _ -> error "f: unexpected value"
g (Just y) = y
g _ = error "g: unexpected argument"
