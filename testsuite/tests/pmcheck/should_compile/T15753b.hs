{-# LANGUAGE PatternSynonyms #-}
module Bug where

import Prelude

pattern Id :: ()
pattern Id = ()

bug :: ()
bug | Id <- id () = ()

