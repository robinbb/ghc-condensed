{-# LANGUAGE ViewPatterns #-}

module Bug where

import Prelude

f :: Maybe a -> Bool
f (id->Nothing)  = False
f (id->(Just _)) = True
