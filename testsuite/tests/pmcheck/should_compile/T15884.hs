{-# LANGUAGE ViewPatterns #-}

module Bug where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Data.Function (id)

f :: Maybe a -> Bool
f (id->Nothing)  = False
f (id->(Just _)) = True
