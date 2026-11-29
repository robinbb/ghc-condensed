{-# LANGUAGE RoleAnnotations #-}

module Roles6 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a b = MkFoo (a b)

type role Foo nominal representational phantom

