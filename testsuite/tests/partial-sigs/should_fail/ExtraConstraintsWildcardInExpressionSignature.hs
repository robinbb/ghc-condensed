{-# LANGUAGE PartialTypeSignatures #-}

module ExtraConstraintsWildcardInExpressionSignature where

import Prelude

foo x y = ((==) :: _ => _) x y
