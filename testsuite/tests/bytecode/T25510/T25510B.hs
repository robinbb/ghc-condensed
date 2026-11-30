{-# LANGUAGE TemplateHaskell #-}

module T25510B where

import Prelude (fromInteger)

import T25510A

b = $(a)
