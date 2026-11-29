{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE TypeFamilies #-}
module T8165_fail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type T a

newtype Loop = MkLoop Loop
  deriving C
