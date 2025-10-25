import React, { useState, useEffect } from 'react';
import { useSelector, useDispatch } from 'react-redux';
import api from '../api.js';
import {
  saveProduct,
  listProducts,
  deleteProduct,
} from '../actions/productActions.js';

function ProductsScreen() {
  const [modalVisible, setModalVisible] = useState(false);
  const [productData, setProductData] = useState({
    id: '',
    name: '',
    price: '',
    image: '/images/p1.jpg',
    brand: '',
    category: '',
    countInStock: '',
    description: '',
  });
  const [uploading, setUploading] = useState(false);
  const [uploadError, setUploadError] = useState('');

  const dispatch = useDispatch();

  const { products } = useSelector(state => state.productList);
  const { success: successSave, loading: loadingSave, error: errorSave } =
    useSelector(state => state.productSave);
  const { success: successDelete } = useSelector(state => state.productDelete);
  const { userInfo } = useSelector(state => state.userSignin);

  useEffect(() => {
    if (successSave) setModalVisible(false);
    dispatch(listProducts());
  }, [dispatch, successSave, successDelete]);

  const openModal = (product = {}) => {
    setModalVisible(true);
    setProductData({
      id: product._id || '',
      name: product.name || '',
      price: product.price || '',
      image: product.image || '/images/p1.jpg',
      brand: product.brand || '',
      category: product.category || '',
      countInStock: product.countInStock || '',
      description: product.description || '',
    });
    setUploadError('');
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setProductData(prev => ({ ...prev, [name]: value }));
  };

  const submitHandler = (e) => {
    e.preventDefault();
    dispatch(saveProduct({
      _id: productData.id,
      name: productData.name,
      price: productData.price,
      image: productData.image,
      brand: productData.brand,
      category: productData.category,
      countInStock: productData.countInStock,
      description: productData.description,
    }));
  };

  const deleteHandler = (productId) => {
    if (window.confirm('Are you sure you want to delete this product?')) {
      dispatch(deleteProduct(productId));
    }
  };

  const handleUploadImage = async (e) => {
    const file = e.target.files[0];
    if (!file) return;

    if (!file.type.startsWith('image/')) {
      setUploadError('Please select an image file');
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      setUploadError('Image size should be less than 5MB');
      return;
    }

    const formData = new FormData();
    formData.append('image', file);

    setUploading(true);
    setUploadError('');

    try {
      let data;
      try {
        ({ data } = await api.post('/api/uploads/s3', formData, {
          headers: { 'Content-Type': 'multipart/form-data', Authorization: `Bearer ${userInfo.token}` },
        }));
      } catch {
        ({ data } = await api.post('/api/uploads', formData, {
          headers: { 'Content-Type': 'multipart/form-data', Authorization: `Bearer ${userInfo.token}` },
        }));
      }

      setProductData(prev => ({ ...prev, image: data.image }));
      setUploading(false);
    } catch (err) {
      setUploadError(err.response?.data?.message || 'Failed to upload image');
      setUploading(false);
    }
  };

  return (
    <div className="content content-margined">
      <div className="product-header">
        <h3>Products</h3>
        <button className="button primary" onClick={() => openModal()}>
          Create Product
        </button>
      </div>

      {modalVisible && (
        <div className="form">
          <form onSubmit={submitHandler}>
            <ul className="form-container">
              <li>
                <h2>{productData.id ? 'Edit Product' : 'Create Product'}</h2>
              </li>
              <li>{loadingSave && <div>Loading...</div>}</li>
              <li>{errorSave && <div className="error">{errorSave}</div>}</li>

              {['name', 'price', 'image', 'brand', 'category', 'countInStock'].map(field => (
                <li key={field}>
                  <label htmlFor={field}>{field.charAt(0).toUpperCase() + field.slice(1)}</label>
                  <input
                    type="text"
                    name={field}
                    id={field}
                    value={productData[field]}
                    onChange={handleChange}
                  />
                </li>
              ))}

              <li>
                <label htmlFor="imageFile">Upload Image</label>
                <input type="file" id="imageFile" onChange={handleUploadImage} accept="image/*" />
                {uploading && <div>Uploading...</div>}
                {uploadError && <div className="error">{uploadError}</div>}
              </li>

              <li>
                <label htmlFor="description">Description</label>
                <textarea
                  name="description"
                  id="description"
                  value={productData.description}
                  onChange={handleChange}
                />
              </li>

              <li>
                <button type="submit" className="button primary">
                  {productData.id ? 'Update' : 'Create'}
                </button>
              </li>
              <li>
                <button type="button" className="button secondary" onClick={() => setModalVisible(false)}>
                  Back
                </button>
              </li>
            </ul>
          </form>
        </div>
      )}

      <div className="product-list">
        <table className="table">
          <thead>
            <tr>
              <th>ID</th>
              <th>Name</th>
              <th>Price</th>
              <th>Category</th>
              <th>Brand</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            {products.map(p => (
              <tr key={p._id}>
                <td>{p._id}</td>
                <td>{p.name}</td>
                <td>${p.price}</td>
                <td>{p.category}</td>
                <td>{p.brand}</td>
                <td>
                  <button className="button" onClick={() => openModal(p)}>Edit</button>{' '}
                  <button className="button" onClick={() => deleteHandler(p._id)}>Delete</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

export default ProductsScreen;
