{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE PatternSynonyms #-}
module T9975b where

import Prelude

data Test = Test { x :: Int }
pattern PTest wat = Test { x = wat }

