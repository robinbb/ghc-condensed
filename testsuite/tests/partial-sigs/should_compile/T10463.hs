{-# LANGUAGE PartialTypeSignatures #-}

module T10463 where

import Data.List ((++))

f (x :: _) = x ++ ""
