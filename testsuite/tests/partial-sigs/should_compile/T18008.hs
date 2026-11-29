{-# LANGUAGE PartialTypeSignatures #-}
module Bug where

import Data.String (String)
import Text.Show (Show)

f :: (forall a. Show a => a -> String) -> _
f s = s ()

