import { FormEvent, useState } from 'react';
import { useNavigate } from 'react-router-dom';

import Button from '@/components/common/Button';
import Input from '@/components/common/Input';
import { useAppDispatch, useAppSelector } from '@/store';
import { createClassroom } from '@/store/slices/classroomSlice';

function CreateClassroom() {
  const navigate = useNavigate();
  const dispatch = useAppDispatch();
  const { loading, error } = useAppSelector((state) => state.classroom);
  const { user } = useAppSelector((state) => state.auth);

  const [formData, setFormData] = useState({
    name: '',
    subject: '',
    description: '',
    grade_level: '',
    is_active: true,
  });

  const [formErrors, setFormErrors] = useState({
    name: '',
    subject: '',
    grade_level: '',
  });

  const validateForm = () => {
    const errors = {
      name: '',
      subject: '',
      grade_level: '',
    };

    if (!formData.name.trim()) {
      errors.name = 'Classroom name is required';
    }

    if (!formData.subject.trim()) {
      errors.subject = 'Subject is required';
    }

    if (!formData.grade_level.trim()) {
      errors.grade_level = 'Grade level is required';
    }

    setFormErrors(errors);
    return !errors.name && !errors.subject && !errors.grade_level;
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();

    if (!validateForm() || !user?.id) {
      return;
    }

    try {
      const result = await dispatch(
        createClassroom({
          ...formData,
          teacher_id: user.id,
        })
      ).unwrap();

      navigate(`/classroom/${result.id}`);
    } catch (err) {
      console.error('Failed to create classroom:', err);
    }
  };

  const handleChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>
  ) => {
    const { name, value, type } = e.target;
    setFormData({
      ...formData,
      [name]: type === 'checkbox' ? (e.target as HTMLInputElement).checked : value,
    });
  };

  return (
    <div className="mx-auto max-w-2xl">
      <div className="mb-6 flex items-center space-x-3">
        <button
          onClick={() => navigate('/classroom')}
          className="text-gray-400 hover:text-gray-600"
        >
          <svg
            className="h-6 w-6"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M15 19l-7-7 7-7"
            />
          </svg>
        </button>
        <div>
          <h1 className="text-3xl font-bold text-gray-900">Create Classroom</h1>
          <p className="mt-1 text-sm text-gray-600">
            Set up a new virtual classroom for your students
          </p>
        </div>
      </div>

      <div className="rounded-lg bg-white p-8 shadow">
        {error && (
          <div className="mb-6 rounded-md bg-red-50 p-4">
            <div className="flex">
              <div className="flex-shrink-0">
                <svg
                  className="h-5 w-5 text-red-400"
                  viewBox="0 0 20 20"
                  fill="currentColor"
                >
                  <path
                    fillRule="evenodd"
                    d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z"
                    clipRule="evenodd"
                  />
                </svg>
              </div>
              <div className="ml-3">
                <p className="text-sm text-red-800">{error}</p>
              </div>
            </div>
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-6">
          <Input
            label="Classroom Name"
            name="name"
            type="text"
            required
            value={formData.name}
            onChange={handleChange}
            error={formErrors.name}
            placeholder="e.g., Advanced Mathematics 2024"
          />

          <Input
            label="Subject"
            name="subject"
            type="text"
            required
            value={formData.subject}
            onChange={handleChange}
            error={formErrors.subject}
            placeholder="e.g., Mathematics, Science, English"
          />

          <div>
            <label
              htmlFor="description"
              className="mb-1 block text-sm font-medium text-gray-700"
            >
              Description
            </label>
            <textarea
              id="description"
              name="description"
              rows={4}
              value={formData.description}
              onChange={handleChange}
              className="w-full rounded-lg border border-gray-300 px-4 py-2 focus:border-primary-500 focus:outline-none focus:ring-1 focus:ring-primary-500"
              placeholder="Provide a brief description of this classroom..."
            />
          </div>

          <div>
            <label
              htmlFor="grade_level"
              className="mb-1 block text-sm font-medium text-gray-700"
            >
              Grade Level <span className="text-red-500">*</span>
            </label>
            <select
              id="grade_level"
              name="grade_level"
              required
              value={formData.grade_level}
              onChange={handleChange}
              className="w-full rounded-lg border border-gray-300 px-4 py-2 focus:border-primary-500 focus:outline-none focus:ring-1 focus:ring-primary-500"
            >
              <option value="">Select grade level</option>
              <option value="K">Kindergarten</option>
              <option value="1">Grade 1</option>
              <option value="2">Grade 2</option>
              <option value="3">Grade 3</option>
              <option value="4">Grade 4</option>
              <option value="5">Grade 5</option>
              <option value="6">Grade 6</option>
              <option value="7">Grade 7</option>
              <option value="8">Grade 8</option>
              <option value="9">Grade 9</option>
              <option value="10">Grade 10</option>
              <option value="11">Grade 11</option>
              <option value="12">Grade 12</option>
            </select>
            {formErrors.grade_level && (
              <p className="mt-1 text-sm text-red-600">{formErrors.grade_level}</p>
            )}
          </div>

          <div className="flex items-center">
            <input
              id="is_active"
              name="is_active"
              type="checkbox"
              checked={formData.is_active}
              onChange={handleChange}
              className="h-4 w-4 rounded border-gray-300 text-primary-600 focus:ring-primary-600"
            />
            <label htmlFor="is_active" className="ml-2 block text-sm text-gray-900">
              Make this classroom active immediately
            </label>
          </div>

          <div className="flex justify-end space-x-3 border-t border-gray-200 pt-6">
            <Button
              type="button"
              variant="outline"
              onClick={() => navigate('/classroom')}
            >
              Cancel
            </Button>
            <Button type="submit" variant="primary" isLoading={loading}>
              Create Classroom
            </Button>
          </div>
        </form>
      </div>
    </div>
  );
}

export default CreateClassroom;
