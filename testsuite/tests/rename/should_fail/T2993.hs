{-# LANGUAGE TypeOperators #-}

-- #2993

module T2993 where

import Prelude

import Prelude ((<*>))  -- in scope on purpose: the suggestion below is about it

foo b a = a <**> b . b

