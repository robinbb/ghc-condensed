module T22513d where

import Data.Maybe (Maybe(Just))
import Prelude (id)  -- in scope on purpose: the warning below is about it

f (Just (x :: id) :: Maybe id) = x