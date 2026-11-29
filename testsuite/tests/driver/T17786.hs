{-# LANGUAGE CPP #-}
module T17786 where
import Prelude  -- prelude-imports: no dump; list the names by hand
#if defined(FOO)
foo = 42

