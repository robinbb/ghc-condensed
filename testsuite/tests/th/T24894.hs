{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE ViewPatterns #-}
module T24894 where

import Prelude

$([d| pattern P x <- (id -> x) |])
