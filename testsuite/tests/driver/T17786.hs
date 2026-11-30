{-# LANGUAGE CPP #-}
module T17786 where
#if defined(FOO)
import Prelude  -- prelude-imports: no dump; list the names by hand

foo = 42

