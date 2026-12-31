{-# LANGUAGE PartialTypeSignatures #-}

module T10463 where

import Prelude

f (x :: _) = x ++ ""
