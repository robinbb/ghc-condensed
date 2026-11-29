{-# OPTIONS_GHC -Wimplicit-field-strictness #-}
{-# LANGUAGE StrictData #-}
module T16836c where

import Data.Bool (Bool)
import Data.Char (Char)

-- unannotated fields warn under StrictData too
data T a = MkT a !Bool ~Char
