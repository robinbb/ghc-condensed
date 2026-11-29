{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TypeFamilies #-}
{-# OPTIONS_GHC -Wall #-}
module Bug where

import Data.Bool (Bool)
import Data.Int (Int)

class C a where
  type T a
  data D a
  m :: a

instance C Int
deriving instance C Bool
