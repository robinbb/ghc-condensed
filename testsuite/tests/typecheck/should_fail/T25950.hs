{-# LANGUAGE PartialTypeSignatures #-}

module T25950 where

import Data.Function (id, ($))

fails :: _ => a
fails = id $ ()
