{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE TemplateHaskell #-}
module LinearTH4 where

import Prelude

$([d| data T where { MkT :: Int %1 -> T } |])
