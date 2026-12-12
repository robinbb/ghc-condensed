module Main where {
import Prelude (Bool(False, True), print);

f x = x;
;
;
g _ z = z;

main = print (g (f False) (f True));
}
