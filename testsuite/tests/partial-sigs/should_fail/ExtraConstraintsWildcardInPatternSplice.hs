{-# LANGUAGE TemplateHaskell #-}
module ExtraConstraintsWildcardInPatternSplice where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo $( [p| (_ :: _) |] ) = ()
