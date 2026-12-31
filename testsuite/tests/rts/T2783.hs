import Prelude
main = print $ do _ <- [ 0 .. 5 ] ; let { y = 5 - y } ; return y
