{-# LANGUAGE PatternSynonyms #-}
module Bug where

import Data.Function (id)

pattern Id :: ()
pattern Id = ()

bug :: ()
bug | Id <- id () = ()

