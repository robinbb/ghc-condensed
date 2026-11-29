{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE PatternSynonyms #-}
module T9975a where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Test = Test { x :: Int }
pattern Test wat = Test { x = wat }

