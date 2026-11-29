import Prelude  -- prelude-imports: no dump; list the names by hand
foreign import ccall "my_func" c_my_func :: IO Int

main = do
    x <- c_my_func
    print x
