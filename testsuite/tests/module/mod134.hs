-- Test that 'hiding' hides the qualified name too

module Main where
import Prelude hiding (length)

main  = do print (Prelude.length "ab")
           length

length = print "length"
