{-# LANGUAGE PartialTypeSignatures #-}

module ExtraConstraintsWildcardInExpressionSignature where

import Data.Eq (Eq((==)))

foo x y = ((==) :: _ => _) x y
