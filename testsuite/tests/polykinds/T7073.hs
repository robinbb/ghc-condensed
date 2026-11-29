{-# LANGUAGE TypeFamilies #-}

module T7073 where

import Data.Int (Int)

class Foo a where
   type Bar a
   type Bar a = Int

