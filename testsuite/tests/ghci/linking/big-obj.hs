import Prelude  -- prelude-imports: no dump; list the names by hand
foreign import ccall "foo" c_foo :: IO Int

main = c_foo >>= print
