-- should fail, Main must *export* main (#414)
module Main () where
import Prelude
main = return ()
