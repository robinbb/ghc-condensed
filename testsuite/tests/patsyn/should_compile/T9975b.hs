{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE PatternSynonyms #-}
module T9975b where

import Data.Int (Int)

data Test = Test { x :: Int }
pattern PTest wat = Test { x = wat }

