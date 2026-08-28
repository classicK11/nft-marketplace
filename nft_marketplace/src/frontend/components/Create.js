import { useState } from 'react'
import { ethers } from "ethers"
import { Row, Form, Button } from 'react-bootstrap'
import { create as ipfsHttpClient } from 'ipfs-http-client'
const client = ipfsHttpClient('https://ipfs.infura.io:5001/api/v0/')

const Create = ({ marketplace, nft }) => {
  const [image, setImage] = useState('')
  const [price, setPrice] = useState(null)
  const [name, setName] = useState('')
  const [description, setDescription] = useState('')
  
  const uploadToIPFS = async (event) => {
    event.preventDefault()
    const file = event.target.files[0]
    if (typeof file !== 'undefined') {
      try {
        const result = await client.add(file) //to upload a file to IPFS using this client, you would typically use the add method provided by the client. 
        console.log(result)
        setImage(`https://ipfs.infura.io/ipfs/${result.path}`) //Ask chatGPT---> How did we get this used for setting the image
      } catch (error){
        console.log("ipfs image upload error: ", error)
      }
    }
  }

  const createNFT = async () => {
    if (!image || !price || !name || !description) return
    try{
      const result = await client.add(JSON.stringify({image, price, name, description})) // Turns the object to a string
      mintThenList(result)
    } catch(error) {
      console.log("ipfs uri upload error: ", error)
      console.log("Uploading....")
    }
  }
  
  const mintThenList = async (result) => {
    // get image URI
    const uri = `https://ipfs.infura.io/ipfs/${result.path}`
    // mint nft 
    // const transaction = await nft.connect(signer).mint(uri)
    // await transaction.wait() ----Ask chatGpt if both functions are thesame
    await(await nft.mint(uri)).wait() // ----How does it work this way
    // get tokenId of new nft 
    const id = await nft.tokenCount()
    // approve marketplace to spend nft
    await(await nft.setApprovalForAll(marketplace.address, true)).wait()
    // add nft to marketplace
    const listingPrice = ethers.utils.parseEther(price.toString())
    await(await marketplace.makeItem(nft.address, id, listingPrice)).wait()
  }

  return (
    <div className="container-fluid mt-5">
      <div className="row">
        <main role="main" className="col-lg-12 mx-auto" style={{ maxWidth: '1000px' }}>
          <div className="content mx-auto">
            <Row className="g-4">
              <Form.Control
                type="file"
                required
                name="file"
                onChange={uploadToIPFS}
              />
              <Form.Control onChange={(e) => setName(e.target.value)} size="lg" required type="text" placeholder="Name" />
              <Form.Control onChange={(e) => setDescription(e.target.value)} size="lg" required as="textarea" placeholder="Description" />
              <Form.Control onChange={(e) => setPrice(e.target.value)} size="lg" required type="number" placeholder="Price in ETH" />
              <div className="d-grid px-0">
                <Button onClick={createNFT} variant="primary" size="lg">
                  Create & List NFT!
                </Button>
              </div>
            </Row>
          </div>
        </main>
      </div>
    </div>
  );
}

export default Create




                  // Things to know
// Explain how the onchange of the uploadIPFS affect the form control?
// Does the mintThenList functions turns the picture to an nft?
// check the mintthenlist function for more question
// Where did we get those components from(form.control, row)?
// Explain the upload to ipfs function and the createNFT function
// where did we get the setApproval function from and why did we call the function?
// Whats the importance of try and catch function and why did we use it?
// What exactly is the client variable saved as?