{-# LANGUAGE PartialTypeSignatures #-}
module Bug where

import Prelude

f :: (forall a. Show a => a -> String) -> _
f s = s ()

