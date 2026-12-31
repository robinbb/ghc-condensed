{-# LANGUAGE PartialTypeSignatures #-}

module T25950 where

import Prelude

fails :: _ => a
fails = id $ ()
