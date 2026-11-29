{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE ViewPatterns #-}
module T24894 where

import Data.Function (id)

$([d| pattern P x <- (id -> x) |])
