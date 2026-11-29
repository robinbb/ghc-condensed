{-# LANGUAGE LinearTypes #-}

module LinearSeq where

import Prelude  -- prelude-imports: no dump; list the names by hand

bad :: a %1 -> ()
bad x = seq x ()
