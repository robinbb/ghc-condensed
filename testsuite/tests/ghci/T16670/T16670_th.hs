{-# LANGUAGE TemplateHaskell #-}

module T16670_th where

import Prelude (fromInteger)

import TH

x = $(th)
