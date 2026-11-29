{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE StandaloneDeriving #-}
module T18271 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a
deriving instance forall a -> C (Maybe a)
