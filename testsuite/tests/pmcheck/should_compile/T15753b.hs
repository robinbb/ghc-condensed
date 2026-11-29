{-# LANGUAGE PatternSynonyms #-}
module Bug where

import Data.Function (id)

{-# COMPLETE Id #-}
pattern Id :: ()
pattern Id = ()

bug :: ()
bug | Id <- id () = ()

