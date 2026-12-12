{-# LANGUAGE LinearTypes #-}
{-# OPTIONS_GHC -fdefer-typed-holes -Wno-typed-holes #-}

module LinearHole where  -- #18491

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

f :: Int %1 -> Bool %1 -> Char
f _x _y = _1
