
{-# LANGUAGE TemplateHaskell #-}

module ModuleB where

import Prelude  -- prelude-imports: no dump; list the names by hand

import ModuleC

$(nothing)

