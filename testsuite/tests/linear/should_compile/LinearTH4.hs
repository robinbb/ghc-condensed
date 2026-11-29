{-# LANGUAGE GADTs #-}
{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE TemplateHaskell #-}
module LinearTH4 where

import Data.Int (Int)

$([d| data T where { MkT :: Int %1 -> T } |])
