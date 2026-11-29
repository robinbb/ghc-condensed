{-# LANGUAGE TypeApplications #-}

module T11456 where

import Data.Int (Int)
import Text.Show (Show(show))

a = show @Int
