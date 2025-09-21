## How to run 

```commandline
# Build Docker image
 docker build -t pythontestapp .
 
 # Run Container interactively to test
 docker run -p 5000:5000 -it pythontestapp
```