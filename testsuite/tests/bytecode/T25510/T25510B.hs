{-# LANGUAGE TemplateHaskell #-}

module T25510B where

import Prelude

import T25510A

b = $(a)
