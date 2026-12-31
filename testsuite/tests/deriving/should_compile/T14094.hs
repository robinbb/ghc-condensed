{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# OPTIONS_GHC -Wall #-}
module Bug where

import Prelude

class C a where
  type T a
  data D a
  m :: a

deriving instance C Bool
