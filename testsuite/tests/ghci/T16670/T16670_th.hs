{-# LANGUAGE TemplateHaskell #-}

module T16670_th where

import Prelude

import TH

x = $(th)
